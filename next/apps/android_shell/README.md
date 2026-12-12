# Квизипедия Light для Android

Это отдельное приложение `org.kotopedia.quiz.shell` для Android 8 и новее. Оно открывает тот же Flutter-интерфейс и обращается к API по адресу `https://quiz.kotopedia.org/v1/`. WebView сохраняет данные этого сайта при смене веб-версии.

В APK входят главная, CanvasKit, MapLibre и стартовые ресурсы. Остальные файлы атласа и иллюстрации загружаются при открытии разделов и кэшируются. Без сети доступна встроенная главная и материалы, которые уже были загружены.

При запуске, возвращении в приложение и раз в минуту на переднем плане оболочка проверяет оба канала обновлений. Если есть новый APK, он имеет приоритет и содержит актуальную веб-версию. Для продолжения нужно нажать «Обновить». Закрыть окно касанием фона или кнопкой «Назад» нельзя.

При обновлении веб-части приложение заново использует совпадающие файлы, проверяет размер и SHA-256 стартовых файлов, переключает версию и перезагружает страницу. Для обновления APK оболочка дополнительно сверяет идентификатор пакета, номер версии и сертификат подписи. Установку подтверждает системный установщик Android. Если загрузка не удалась, можно повторить её той же кнопкой.

## Сборка в Windows

Нужны JDK 21, Android SDK с платформой 36, Python и Flutter проекта. Команды выполняются из корня репозитория. Можно взять готовую Web-сборку, которая уже обращается к API сайта.

```powershell
Push-Location next/apps/quiz_app
flutter build web --release --pwa-strategy none --dart-define=QM_API_BASE_URL=https://quiz.kotopedia.org
Pop-Location

New-Item -ItemType Directory -Force .run/quiz-shell | Out-Null
curl.exe -fS https://registry.npmjs.org/maplibre-gl/-/maplibre-gl-6.4.1.tgz -o .run/quiz-shell/maplibre.tgz
python next/apps/android_shell/bundle.py --web next/apps/quiz_app/build/web `
  --maplibre .run/quiz-shell/maplibre.tgz --channel .run/quiz-shell/site/app-bundle `
  --seed .run/quiz-shell/seed/web --build-id quiz-android-1 --generation 1

$seed = (Resolve-Path .run/quiz-shell/seed).Path
./next/apps/android_shell/gradlew.bat -p next/apps/android_shell `
  :app:testDebugUnitTest :app:assembleDebug "-PseedDir=$seed"
```

APK для проверки находится в `app/build/outputs/apk/debug/app-debug.apk` внутри этого каталога. Тестовый экземпляр имеет отдельный идентификатор `org.kotopedia.quiz.shell.debug` и проверяет веб-обновления. Канал установки APK включён в подписанной сборке. Для неё нужны `:app:assembleRelease` и переменные `QM_ANDROID_KEYSTORE`, `QM_ANDROID_STORE_PASSWORD`, `QM_ANDROID_KEY_ALIAS`, `QM_ANDROID_KEY_PASSWORD`. Используйте один ключ подписи для всех APK этого канала.

## Публикация обновлений

Если меняется оболочка, увеличьте `-PandroidVersionCode` и соберите подписанный APK с актуальным каталогом `seed/web`. Публикуйте манифест веб-версии, APK и его метаданные вместе. Для последующих обновлений только веб-части сохраните подписанный APK и его метаданные.

- Размещайте каталог `app-bundle` под корнем сайта. Конфигурация `next/infra/production/nginx.conf` отдаёт отсутствующие файлы канала с кодом 404.
- Для новой веб-версии выберите новый `build-id` и увеличьте `generation`. Сначала перенесите весь каталог `app-bundle/<build-id>/`, затем атомарно замените `app-bundle/manifest.json`. Сохраняйте предыдущий каталог, чтобы уже открытые приложения продолжали получать файлы своей версии.
- Для локальной сборки APK задайте увеличенный `-PandroidVersionCode`. Добавьте подписанный APK в подготовленный канал командой ниже.

```powershell
python next/apps/android_shell/apk_release.py <release.apk> `
  --channel .run/quiz-shell/site/app-bundle --aapt <aapt2.exe> `
  --apksigner <apksigner.bat> --certificate <SHA-256-код-сертификата>
```

До публикации канала стартовый APK запускается со встроенной версией. Для остальных материалов он может использовать текущие файлы сайта, если их контрольные суммы совпадают с манифестом APK.
