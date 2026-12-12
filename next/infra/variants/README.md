# Quiz Master build variants

Web and Android builds share the quiz API. Light clients open the deployed Web app.

| Variant | Delivery | Build |
| --- | --- | --- |
| Web | Flutter Web | Web in WSL |
| Native Android | Flutter APK | Android on Windows |
| Light Android | Android WebView APK | LightAndroid on Windows |
| Native Windows | Flutter runner | See the Windows build script |
| Light Windows | Edge in app mode | light-desktop/Install-QuizMasterLight.ps1 |

Web keeps the deployment-controller-compatible form `quiz-<commit12>`. Native
and Light artifacts include their variant in the build ID because they are not
web deployment images.

## Build hosts

`build-remote.ps1` follows Language Learner's two-host pattern. `Gaming` maps
to the LAN gaming laptop alias `llbuild-laptop`; `Desktop` maps to the ZeroTier
desktop alias `llbuild`. The aliases and WSL distribution are deliberately
parameters so this repository contains no host address or credential.

Run a read-only probe first:

```powershell
pwsh next/infra/variants/build-remote.ps1 -Action Probe -BuildHost Gaming
pwsh next/infra/variants/build-remote.ps1 -Action Probe -BuildHost Desktop
```

Builds send a clean archive of a specified committed revision to a temporary
remote directory. Web builds run in the hosts' WSL. Android builds run on their
Windows side with Flutter and the Android SDK. Native Android needs Java 21
for MapLibre. On Gaming, the build uses the private JDK at
`%LOCALAPPDATA%\QuizMaster\jdk-21`. On other hosts provide that directory
or configure Gradle to use JDK 21. They do not
deploy, mutate a database, or use the production cluster. The script verifies
the toolchain and SHA-256 before copying an artifact back to
`next/apps/quiz_app/build/remote/<build-id>/`.

```powershell
pwsh next/infra/variants/build-remote.ps1 -Action Web -BuildHost Gaming -Revision HEAD
pwsh next/infra/variants/build-remote.ps1 -Action Android -BuildHost Desktop -Revision HEAD
pwsh next/infra/variants/build-remote.ps1 -Action LightAndroid -BuildHost Gaming -Revision HEAD
```

Both Android variants currently use debug signing for local testing. Publishing
an update to the existing Android channel requires its original application ID,
version progression and signing key. The Windows Light installer creates a
shortcut to the deployed site. It requires Edge and an internet connection.
