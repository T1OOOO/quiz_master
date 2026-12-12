# Quiz Master Light for Windows

This is a local Edge app-mode launcher. It opens the production web app in its
own window, so it stays current whenever the web app is updated.

```powershell
pwsh next/infra/variants/light-desktop/Install-QuizMasterLight.ps1
```

The launcher only accepts `https://quiz.kotopedia.org/`. It creates one
shortcut on the current user's desktop and does not install software or alter
the site.
