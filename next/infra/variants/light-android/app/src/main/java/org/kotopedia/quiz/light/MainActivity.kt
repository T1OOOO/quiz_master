package org.kotopedia.quiz.light

import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.activity.addCallback

/**
 * A deliberately small, network-only shell. Quiz content, scoring and routing
 * stay at quiz.kotopedia.org so Light always has the same product as Web.
 */
class MainActivity : ComponentActivity() {
    private lateinit var web: WebView
    private lateinit var offline: View

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        web = WebView(this).apply {
            setBackgroundColor(getColor(R.color.quiz_light_background))
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.databaseEnabled = false
            settings.mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            settings.setSupportMultipleWindows(false)
            webViewClient = QuizClient()
        }
        offline = offlineView()
        setContentView(FrameLayout(this).apply {
            setBackgroundColor(getColor(R.color.quiz_light_background))
            addView(web, FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            addView(offline, FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
        })
        onBackPressedDispatcher.addCallback(this) {
            if (offline.visibility == View.VISIBLE) {
                offline.visibility = View.GONE
            } else if (web.canGoBack()) {
                web.goBack()
            } else {
                moveTaskToBack(true)
            }
        }
        load(intent?.data)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        load(intent.data)
    }

    private fun load(link: Uri? = null) {
        if (!online()) {
            showOffline()
            return
        }
        offline.visibility = View.GONE
        val url = link?.takeIf(::isQuizUrl)?.toString() ?: BASE_URL
        web.loadUrl(url)
    }

    private fun online(): Boolean {
        val manager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = manager.activeNetwork ?: return false
        val caps = manager.getNetworkCapabilities(network) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }

    private fun showOffline() {
        web.stopLoading()
        offline.visibility = View.VISIBLE
    }

    private fun isQuizUrl(uri: Uri): Boolean =
        uri.scheme.equals("https", ignoreCase = true) && uri.host.equals(HOST, ignoreCase = true)

    private inner class QuizClient : WebViewClient() {
        override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
            val uri = request.url
            if (isQuizUrl(uri)) return false
            // Only ordinary HTTPS links leave the app. Intent/file/content URLs are
            // rejected, so a page cannot use the shell as a privileged URL opener.
            if (uri.scheme.equals("https", ignoreCase = true)) {
                runCatching { startActivity(Intent(Intent.ACTION_VIEW, uri)) }
            }
            return true
        }

        override fun onReceivedError(view: WebView, request: WebResourceRequest, error: WebResourceError) {
            if (request.isForMainFrame) showOffline()
        }
    }

    private fun offlineView(): View = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        gravity = Gravity.CENTER
        setPadding(dp(28), dp(28), dp(28), dp(28))
        setBackgroundColor(getColor(R.color.quiz_light_background))
        addView(TextView(context).apply {
            text = getString(R.string.offline_title)
            setTextColor(getColor(R.color.quiz_light_text))
            textSize = 24f
            gravity = Gravity.CENTER
        })
        addView(TextView(context).apply {
            text = getString(R.string.offline_detail)
            setTextColor(getColor(R.color.quiz_light_secondary))
            textSize = 16f
            gravity = Gravity.CENTER
            setPadding(0, dp(12), 0, dp(20))
        })
        addView(Button(context).apply {
            text = getString(R.string.retry)
            setOnClickListener { load() }
        })
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    companion object {
        private const val HOST = "quiz.kotopedia.org"
        private const val BASE_URL = "https://quiz.kotopedia.org/"
    }
}
