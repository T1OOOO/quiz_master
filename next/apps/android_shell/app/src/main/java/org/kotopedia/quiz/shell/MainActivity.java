package org.kotopedia.quiz.shell;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

public final class MainActivity extends Activity {
    private static final long CHECK_INTERVAL = 5 * 60 * 1000L;
    private static final long LAUNCH_TIMEOUT = 16_000L;
    private static final Executor IO = Executors.newSingleThreadExecutor();
    private final Handler timer = new Handler(Looper.getMainLooper());
    private final Runnable scheduled = new Runnable() {
        @Override public void run() {
            checkUpdates(false);
            timer.postDelayed(this, CHECK_INTERVAL);
        }
    };
    private final Runnable launchCheck = this::checkLaunch;
    private final Runnable launchDeadline = this::revealWeb;
    private WebBundles bundles;
    private FrameLayout content;
    private View launch;
    private LinearLayout page;
    private WebView web;
    private TextView status;
    private ApkUpdates.Release apk;
    private Path waitingToInstall;
    private boolean busy, started;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        content = new FrameLayout(this);
        content.setBackgroundColor(0xfff7f3e9);
        content.setOnApplyWindowInsetsListener((view, insets) -> {
            if (android.os.Build.VERSION.SDK_INT >= 30) {
                android.graphics.Insets area = insets.getInsets(
                        android.view.WindowInsets.Type.systemBars() | android.view.WindowInsets.Type.displayCutout());
                view.setPadding(area.left, area.top, area.right, area.bottom);
            }
            return insets;
        });
        launch = getLayoutInflater().inflate(R.layout.quiz_launch, content, false);
        content.addView(launch);
        setContentView(content);
        IO.execute(() -> {
            try {
                WebBundles prepared = new WebBundles(this);
                runOnUiThread(() -> {
                    if (isFinishing() || isDestroyed()) return;
                    bundles = prepared;
                    openWeb(state);
                    if (started) timer.post(scheduled);
                });
            } catch (Exception invalidSeed) {
                Log.e("QuizShell", "Unable to load the embedded application", invalidSeed);
                runOnUiThread(() -> {
                    if (isFinishing() || isDestroyed()) return;
                    launch.findViewById(R.id.launch_spinner).setVisibility(View.GONE);
                    ((TextView) launch.findViewById(R.id.launch_message)).setText(R.string.seed_failed);
                });
            }
        });
    }

    private void openWeb(Bundle state) {
        page = new LinearLayout(this);
        page.setOrientation(LinearLayout.VERTICAL);
        page.setBackgroundColor(0xfff7f3e9);
        page.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        LinearLayout header = new LinearLayout(this);
        header.setGravity(Gravity.CENTER_VERTICAL);
        header.setPadding(dp(12), 0, dp(8), 0);
        status = new TextView(this);
        status.setTextColor(0xff204038);
        status.setMaxLines(1);
        status.setEllipsize(TextUtils.TruncateAt.END);
        header.addView(status, new LinearLayout.LayoutParams(0, -2, 1));
        Button updates = new Button(this, null, android.R.attr.borderlessButtonStyle);
        updates.setText(R.string.updates);
        updates.setAllCaps(false);
        updates.setOnClickListener(view -> updateMenu());
        header.addView(updates, new LinearLayout.LayoutParams(-2, dp(46)));
        page.addView(header, new LinearLayout.LayoutParams(-1, -2));

        web = new WebView(this);
        web.setBackgroundColor(0xfff7f3e9);
        web.getSettings().setJavaScriptEnabled(true);
        web.getSettings().setUserAgentString(
                web.getSettings().getUserAgentString() + " QuizipediaAndroidShell/1");
        web.getSettings().setDomStorageEnabled(true);
        web.getSettings().setAllowFileAccess(false);
        web.getSettings().setAllowContentAccess(false);
        web.getSettings().setMixedContentMode(android.webkit.WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        web.setWebViewClient(new WebViewClient() {
            @Override public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
                return bundles.response(request);
            }

            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                if (!request.isForMainFrame() || WebBundles.onOrigin(request.getUrl())) return false;
                openExternal(request.getUrl());
                return true;
            }

            @Override public void onPageCommitVisible(WebView view, String url) {
                if (launch == null || !WebBundles.onOrigin(Uri.parse(url))) return;
                timer.removeCallbacks(launchCheck);
                timer.post(launchCheck);
            }

            @Override public void onReceivedError(WebView view, WebResourceRequest request,
                    WebResourceError error) {
                if (request.isForMainFrame()) revealWeb();
            }
        });
        page.addView(web, new LinearLayout.LayoutParams(-1, 0, 1));
        content.addView(page, 0, new FrameLayout.LayoutParams(-1, -1));
        refreshStatus();
        timer.postDelayed(launchDeadline, LAUNCH_TIMEOUT);
        if (state == null || web.restoreState(state) == null) {
            web.loadUrl(WebBundles.ORIGIN + "/#/quizipedia");
        }
    }

    private void checkLaunch() {
        if (launch == null || isFinishing() || isDestroyed()) return;
        // startup.js removes app-startup after Flutter draws its first frame.
        web.evaluateJavascript("(function(){"
                + "var startup=document.getElementById('app-startup');"
                + "var retry=document.getElementById('startup-retry');"
                + "return document.readyState!=='loading' && (!startup || (retry && !retry.hidden));"
                + "})()", ready -> {
                    if (launch == null || isFinishing() || isDestroyed()) return;
                    if ("true".equals(ready)) revealWeb();
                    else timer.postDelayed(launchCheck, 120);
                });
    }

    private void revealWeb() {
        if (launch == null || isFinishing() || isDestroyed()) return;
        timer.removeCallbacks(launchCheck);
        timer.removeCallbacks(launchDeadline);
        View overlay = launch;
        launch = null;
        page.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_AUTO);
        overlay.animate().alpha(0).setDuration(180)
                .withEndAction(() -> content.removeView(overlay)).start();
    }

    @Override protected void onStart() {
        super.onStart();
        started = true;
        if (bundles != null) {
            timer.removeCallbacks(scheduled);
            timer.post(scheduled);
        }
    }

    @Override protected void onResume() {
        super.onResume();
        if (waitingToInstall != null && getPackageManager().canRequestPackageInstalls()) {
            Path file = waitingToInstall;
            waitingToInstall = null;
            openInstaller(file);
        }
    }

    @Override protected void onStop() {
        started = false;
        timer.removeCallbacks(scheduled);
        super.onStop();
    }

    @Override protected void onSaveInstanceState(Bundle state) {
        if (web != null) web.saveState(state);
        super.onSaveInstanceState(state);
    }

    @SuppressWarnings("deprecation")
    @Override public void onBackPressed() {
        if (web != null && web.canGoBack()) web.goBack();
        else moveTaskToBack(true);
    }

    @Override protected void onDestroy() {
        timer.removeCallbacks(launchCheck);
        timer.removeCallbacks(launchDeadline);
        if (web != null) {
            web.stopLoading();
            ((ViewGroup) web.getParent()).removeView(web);
            web.destroy();
        }
        super.onDestroy();
    }

    private void checkUpdates(boolean interactive) {
        if (busy) return;
        busy = true;
        IO.execute(() -> {
            ApkUpdates.Release latest = null;
            boolean channelAvailable = false;
            try {
                bundles.check();
                channelAvailable = true;
            } catch (Exception unavailable) {
                Log.d("QuizShell", "Web update channel is unavailable");
            }
            if (!BuildConfig.DEBUG) {
                try {
                    latest = ApkUpdates.check(this);
                    channelAvailable = true;
                } catch (Exception unavailable) {
                    Log.d("QuizShell", "APK update channel is unavailable");
                }
            }
            ApkUpdates.Release result = latest;
            boolean checked = channelAvailable;
            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed()) return;
                apk = result;
                busy = false;
                refreshStatus();
                if (interactive) {
                    if (apk != null || bundles.readyId() != null) updateMenu();
                    else Toast.makeText(this, checked ? R.string.no_update : R.string.update_unavailable,
                            Toast.LENGTH_SHORT).show();
                }
            });
        });
    }

    private void refreshStatus() {
        status.setText(bundles.readyId() != null ? R.string.web_ready
                : apk != null ? R.string.apk_ready : R.string.app_name);
    }

    private void updateMenu() {
        List<String> labels = new ArrayList<>();
        List<Runnable> actions = new ArrayList<>();
        if (bundles.readyId() != null) {
            labels.add(getString(R.string.apply_web));
            actions.add(() -> {
                if (bundles.applyReady()) {
                    refreshStatus();
                    web.reload();
                }
            });
        }
        if (apk != null) {
            ApkUpdates.Release candidate = apk;
            labels.add(getString(R.string.install_apk, candidate.name()));
            actions.add(() -> prepareApk(candidate));
        }
        labels.add(getString(R.string.check_now));
        actions.add(() -> checkUpdates(true));
        new AlertDialog.Builder(this)
                .setTitle(getString(R.string.version_title, bundles.activeId()))
                .setItems(labels.toArray(new String[0]), (dialog, index) -> actions.get(index).run())
                .setNegativeButton(android.R.string.cancel, null)
                .show();
    }

    private void prepareApk(ApkUpdates.Release release) {
        if (busy) return;
        busy = true;
        status.setText(R.string.apk_downloading);
        IO.execute(() -> {
            Path file = null;
            try {
                file = ApkUpdates.download(this, release);
            } catch (Exception invalid) {
                Log.w("QuizShell", "APK download did not pass verification");
            }
            Path confirmed = file;
            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed()) return;
                busy = false;
                refreshStatus();
                if (confirmed == null) {
                    Toast.makeText(this, R.string.apk_failed, Toast.LENGTH_LONG).show();
                } else if (!getPackageManager().canRequestPackageInstalls()) {
                    waitingToInstall = confirmed;
                    try {
                        startActivity(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:" + getPackageName())));
                    } catch (ActivityNotFoundException unavailable) {
                        waitingToInstall = null;
                        Toast.makeText(this, R.string.apk_failed, Toast.LENGTH_LONG).show();
                    }
                } else openInstaller(confirmed);
            });
        });
    }

    private void openInstaller(Path file) {
        Uri uri = new Uri.Builder().scheme("content").authority(getPackageName() + ".updates")
                .appendPath(file.getFileName().toString()).build();
        try {
            startActivity(new Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, "application/vnd.android.package-archive")
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
        } catch (ActivityNotFoundException unavailable) {
            Toast.makeText(this, R.string.apk_failed, Toast.LENGTH_LONG).show();
        }
    }

    private void openExternal(Uri uri) {
        if (!"https".equals(uri.getScheme()) && !"http".equals(uri.getScheme())) return;
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, uri));
        } catch (ActivityNotFoundException ignored) {
            Toast.makeText(this, R.string.browser_unavailable, Toast.LENGTH_SHORT).show();
        }
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }
}
