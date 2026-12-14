{{flutter_js}}
{{flutter_build_config}}

(() => {
  const step = detail => window.dispatchEvent(new CustomEvent('quiz-startup-step', {detail}));
  const failed = error => {
    console.error(error);
    window.dispatchEvent(new Event('quiz-startup-failed'));
  };
  step(1);
  _flutter.loader.load({
    onEntrypointLoaded: async initializer => {
      try {
        step(2);
        const engine = await initializer.initializeEngine();
        step(3);
        await engine.runApp();
      } catch (error) { failed(error); }
    }
  }).catch(failed);
})();
