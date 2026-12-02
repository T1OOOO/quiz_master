# Quizipedia production releases

- **Web** is the site and its installable browser app.
- **Light** is the Android shell (`org.kotopedia.quiz.shell`). It downloads Web
  resources from the versioned bundle channel.
- **Native** is the separate Flutter Android app in `next/apps/quiz_app/android`.

Ship Web and Light resources together. From the isolated release checkout,
build Flutter with `--pwa-strategy none` and
`--dart-define=QM_BUILD_ID=quiz-<first 12 hex digits of the commit>`.
Keep the exact previous production Web output as the base for the next release.

From the working checkout, run `publish_frontend.ps1` with:

- `-Web` for the verified Flutter Web output
- `-PreviousWeb` for the retained production Web output
- `-Commit` for the full Git commit used to build `-Web`
- `-MapLibre` for the pinned MapLibre GL 6.4.1 archive
- `-Output` for a new directory to retain the release and its verification logs
- `-SshKey` for the Quizipedia production host

The command builds the image, rehearses on a restored database, and publishes
and verifies Web and Light resources. It reuses the published Light APK for
frontend-only releases. Changes to the shell's Android code or build settings
trigger a new signed Light APK. `-UpdateLightApk` explicitly rebuilds the APK
for a shell release, and `-InitializeAndroidChannel` is for first publication.
For a new Light APK the publisher needs JDK 21, Android SDK 36, and the signing
credential from the [Light README](../../apps/android_shell/README.md).
The Native app has its own release when its installed code or device
integrations change.

The Web site serves the current build on the next load. Light
downloads verified Web resources automatically and activates them on the next
launch. Android's installer confirms APK updates. The same image contains both
channels. Old versioned resources stay available across normal upgrades and
unchanged Android files share content-addressed storage. To roll clients forward
from an already adopted bad version, rebuild the last working source into a new
release with a higher generation.

## Production static asset validation

`nginx.conf` is the canonical production configuration. Immutable Web packages normalize mtimes for reproducibility. Because Nginx's default ETag depends on mtime and length, different equal-length assets can share a validator. The server disables ETag generation and If-Modified-Since handling, while preserving `Cache-Control: no-cache`. Conditional requests therefore fetch the current bytes. Last-Modified can still appear in responses, but Nginx does not use it to return 304.

The policy follows the official [ETag](https://nginx.org/en/docs/http/ngx_http_core_module.html#etag) and [If-Modified-Since](https://nginx.org/en/docs/http/ngx_http_core_module.html#if_modified_since) directives. The tradeoff is additional transfer during revalidation, with existing gzip compression retained.

`check_cache_validators.py` exercises both the original and corrected configuration in disposable Nginx containers. It requires an existing local image and Docker on a Linux host. It publishes only random loopback ports, starts no API, and cleans up only its own containers and temporary files.

```sh
python3 check_cache_validators.py --image EXISTING_IMAGE --baseline ORIGINAL_CONF --fixed nginx.conf
```

`Dockerfile.cache-hotfix` supports a configuration-only release from an already verified application image. The release controller must check the base image ID before and after the build, prohibit pulls, prove all application files remain identical, preserve the application build metadata, and prepare a separate immutable image plus reviewed Helm cutover/rollback. A later full package must copy this configuration from its frozen Git source. No database migration or application rebuild is implied by this image layer.

The article-only release `quiz-2026.10.13-article-only-ffa2716` was published as Helm revision 48 with 244 Reader articles. Its reviewed controller is `docs/rewrite-agents/tasks/HOME_ALONE_BINDING_20261013/prepare_article_package.py`; preparation, independent review and published verification are recorded in `docs/rewrite-agents/tasks/HOME_ALONE_RELEASE_20261013/`. The application remains Flutter/Dart, and `main.dart.js` is compiled Flutter Web output.

That controller copies the approved configuration from its frozen Git source, rejects missing or changed configuration and absent Dockerfile copy instructions, and checks staged and built-image configuration hashes before Helm actions. It pins the previous Helm47 image, approved configuration and reviewed 244-article Reader bytes. It preserves all 25 Home Alone questions, checks exactly two new article bindings, retains the other full-pack binding checks, and rejects missing or duplicated build-prefix template anchors. These historical pins must be reviewed and updated for a future release; do not rerun this controller against the now-published Helm48 deployment. Retained regression packages use older compiler outputs solely to test packaging and must not be deployed. Future publication still requires fresh builds and all release gates.
