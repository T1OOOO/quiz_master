(() => {
  let lastBuild = null;
  let checking = false;

  const checkForUpdate = async () => {
    if (!lastBuild || checking || document.visibilityState !== 'visible') return;
    checking = true;
    try {
      const response = await fetch('/version.json?resume=' + Date.now(), {
        cache: 'no-store',
        headers: {'Cache-Control': 'no-cache'},
      });
      if (!response.ok) return;
      const version = await response.json();
      if (version.build_id && version.build_id !== lastBuild &&
          !document.getElementById('quiz-update-available')) {
        const banner = document.createElement('button');
        banner.type = 'button';
        banner.id = 'quiz-update-available';
        banner.textContent = 'Доступна новая версия. Обновить';
        banner.style.cssText =
            'position:fixed;z-index:10000;left:50%;bottom:20px;transform:translateX(-50%);padding:10px 16px;border-radius:999px;background:#1d3557;color:#fff;font:14px sans-serif;cursor:pointer;box-shadow:0 4px 16px #0004';
        banner.addEventListener('click', () => window.location.reload());
        document.body.append(banner);
      }
    } catch (_) {
      // A transient network failure must not interrupt the current quiz.
    } finally {
      checking = false;
    }
  };
  window.quizRuntimeBuild = (id) => { lastBuild = id; checkForUpdate(); };
  document.addEventListener('visibilitychange', checkForUpdate);
  window.addEventListener('focus', checkForUpdate);
  const isAtlas = () => location.hash.split('?')[0] === '#/atlas/map-preview';
  if (isAtlas()) {
    const atlasEngine = document.createElement('link');
    atlasEngine.rel = 'modulepreload';
    // Keep this URL in sync with the web map engine loader.
    atlasEngine.href = 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.mjs';
    document.head.append(atlasEngine);
  }
  const startup = document.getElementById('app-startup');
  const message = document.getElementById('startup-message');
  const retry = document.getElementById('startup-retry');
  const homeAtlas = document.getElementById('startup-home-atlas');
  const syncHomeAtlas = () => {
    const route = location.hash.split('?')[0];
    homeAtlas.hidden = route !== '' && route !== '#/quizipedia';
    message.textContent = isAtlas()
      ? 'Загружаем карту…'
      : 'Загружаем квизы и учебные материалы…';
  };
  syncHomeAtlas();
  window.addEventListener('hashchange', syncHomeAtlas);
  if (isAtlas()) {
    const preview = document.createElement('div');
    preview.id = 'atlas-start-map';
    preview.setAttribute('aria-hidden', 'true');
    const status = document.getElementById('atlas-startup-template');
    if (status) preview.append(status.content.cloneNode(true));
    const image = new Image();
    let revealed = false;
    const leaveAtlas = () => {
      if (!isAtlas()) revealAtlas();
    };
    const revealAtlas = () => {
      if (revealed) return;
      revealed = true;
      clearTimeout(revealDeadline);
      window.removeEventListener('hashchange', leaveAtlas);
      delete window.quizAtlasLandReady;
      if (preview.isConnected) {
        preview.remove();
        performance.mark('atlas-preview-dismissed');
      }
      startup.classList.remove('atlas-startup');
    };
    const revealDeadline = setTimeout(revealAtlas, 25000);
    window.quizAtlasLandReady = revealAtlas;
    window.addEventListener('hashchange', leaveAtlas);
    image.src = 'atlas-overview.webp';
    image.decode().then(() => {
      if (revealed) return;
      startup.classList.add('atlas-startup');
      message.textContent = 'Загружаем карту…';
      document.body.prepend(preview);
      requestAnimationFrame(() => requestAnimationFrame(() => {
        if (preview.isConnected) performance.mark('atlas-preview-painted');
      }));
    }).catch(revealAtlas);
  }
  const showRecovery = (text) => {
    window.quizAtlasLandReady?.();
    window.removeEventListener('hashchange', syncHomeAtlas);
    message.textContent = text;
    retry.hidden = false;
  };
  const delayed = window.setTimeout(() => {
    showRecovery('Первый запуск может занять больше времени: загружается приложение. Проверьте подключение, если загрузка не завершается.');
  }, 15000);
  retry.addEventListener('click', () => window.location.reload());
  window.addEventListener('flutter-first-frame', () => {
    window.clearTimeout(delayed);
    window.removeEventListener('hashchange', syncHomeAtlas);
    startup.remove();
  }, { once: true });
  // Capture failures of the app bootstrap without hiding the retry action.
  window.addEventListener('error', (event) => {
    if (event.target?.id !== 'flutter-startup') return;
    window.clearTimeout(delayed);
    showRecovery('Не удалось загрузить приложение. Проверьте подключение и повторите попытку.');
  }, true);
})();
