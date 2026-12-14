(() => {
  // Flutter owns the update prompt. Keeping bootstrap passive prevents an
  // untranslated browser banner and never reloads an unfinished quiz.
  window.quizRuntimeBuild = () => {};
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
  // Count completed transfers, excluding HTTP cache hits and decoded size.
  let bytes = 0;
  let transfers;
  const showBytes = () => {
    const text = (bytes / 1000000).toFixed(2).replace('.', ',') + ' МБ';
    document.querySelectorAll('[data-download]').forEach(el => { el.textContent = text; });
  };
  if (window.PerformanceObserver?.supportedEntryTypes?.includes('resource')) {
    transfers = new PerformanceObserver(list => {
      for (const entry of list.getEntries()) {
        if (entry.transferSize > 0) bytes += entry.encodedBodySize;
      }
      showBytes();
    });
    transfers.observe({ type: 'resource', buffered: true });
  }
  let stage = 0;
  const advance = (step) => {
    stage = Math.max(stage, step);
    document.querySelectorAll('progress.startup-progress').forEach(bar => { bar.value = stage; });
    showBytes();
    if (retry.hidden && !isAtlas() && stage < 4) {
      message.textContent = ['Загружаем приложение…', 'Загружаем модули…',
        'Готовим интерфейс…', 'Открываем страницу…'][stage];
    }
  };
  window.addEventListener('quiz-startup-step', e => advance(e.detail));
  advance(0);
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
      advance(stage);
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
    advance(4);
    transfers?.disconnect();
    startup.remove();
  }, { once: true });
  // Capture failures of the app bootstrap without hiding the retry action.
  window.addEventListener('quiz-startup-failed', () => {
    clearTimeout(delayed);
    showRecovery('Не удалось открыть приложение. Проверьте подключение и повторите попытку.');
  }, {once: true});
  window.addEventListener('error', (event) => {
    if (event.target?.id !== 'flutter-startup') return;
    window.clearTimeout(delayed);
    showRecovery('Не удалось загрузить приложение. Проверьте подключение и повторите попытку.');
  }, true);
})();
