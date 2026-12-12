# Возобновление после перезагрузки 12 декабря 2026

Ветка codex/quiz-ui-dec12, worktree C:/Users/Alexey_Matvienko/.codex/worktrees/quiz-ui-dec12/quiz_master. Задача quiz_master-s1vq in_progress в E:/Projects/quiz_master. Изменения отправлены в origin. Пользователь попросил записать остановку для перезагрузки.

Пожелания — тёмный стиль по умолчанию, автоматическая проверка APK и веб-части, обязательное окно с одной кнопкой «Обновить». Сделаны Web 9a704db4499e и Android Light 84d61bd8 с тем же Web внутри, код APK 116. Явная настройка темы сохранена. APK 53 не умеет показывать новое окно, первый переход на 116 через старое меню или ссылку после публикации. Android всё равно запросит подтверждение системного установщика.

Проверены 2 Flutter-теста, 3 Java и 4 Python, локальный Chrome 361/1360 включая светлую системную тему и недопустимость закрытия окна, release и сертификат APK совпал с 53. Эмулятор 5580 запускался read-only, остановлен для перезагрузки. Проверить установку и запуск отдельно, результат пока не подтверждён.

В 23:05 МСК запущен только stage, шаг 2/3 docker build, SSH может прерваться при перезагрузке. Rollout НЕ запускался. Сайт https://quiz.kotopedia.org остался на quiz-432146658e8b, Helm 115, APK 53. Диск близко к 20%, проверку не ослаблять. Для места ранее сжаты 3 неиспользуемые репетиционные копии с побайтной проверкой и снят тестовый, никогда не опубликованный образ fa70e2f466d4.

Из next/apps/quiz_app в указанном worktree, PowerShell
    $d="$env:TEMP/qm-update116"
    $save="$env:LOCALAPPDATA/QuizipediaResume116"
    $tag='quiz-9a704db4499e'
    $homeRemote='/opt/quiz-master/atlas-20261119'
    $key='C:/Users/Alexey_Matvienko/.ssh/ll_deploy_ed25519'
    $hostRemote='root@192.236.188.33'
    $qa=Get-Content "$d/args.json" -Raw|ConvertFrom-Json
    ssh -i $key -o BatchMode=yes -o StrictHostKeyChecking=yes $hostRemote "cd $homeRemote && ls -l $tag* && df -B1 . && export KUBECONFIG=/etc/rancher/k3s/k3s.yaml && helm history quiz-master -n quiz-master --max 1 && ps -eo pid,etime,comm | grep docker"

Если TEMP очищен, использовать $save вместо $d. Там копия архива, скриптов, логов, manifest и подписанного APK. При необходимости извлечь обычные файлы pack/web из tar.gz без symlink. В архиве 9700 относительных ссылок на предыдущие объекты, проверяются внутри Docker. Не публиковать пока не подтверждён stage. Если процесс ещё идёт, дождаться. Если receipt отсутствует и процесс завершился, сверить удалённый SHA256 архива с args[1] и скрипт с локальным. При совпадении повторить только stage по уже переданному архиву
    ssh -i $key -o BatchMode=yes -o StrictHostKeyChecking=yes $hostRemote "cd $homeRemote && test ! -e $tag.receipt && bash -n $tag-web-release.sh && bash $tag-web-release.sh stage $($qa -join ' ')" *> "$d/stage.log"
При наличии receipt сверить его поля с args, digest в k3s, Helm и локальные доказательства. Если SSH потерял последнюю строку, использовать проверенную удалённую квитанцию как источник для проверки stage в rollout.ps1, не подделывать лог.
    pwsh -NoProfile -File "$d/rollout.ps1"
После успеха проверить /version.json, /app-bundle/manifest.json generation 116, /app-bundle/android/latest.json и APK, выполнить
    python -X utf8 "$d/verify.py"
    python -X utf8 "$d/verify-flow.py" https://quiz.kotopedia.org public
Закрыть beads только после публикации, sync, git push. Указать ссылку на /app-bundle/android/quizipedia-116.apk и ограничения Android. Не менять грязный основной checkout.
