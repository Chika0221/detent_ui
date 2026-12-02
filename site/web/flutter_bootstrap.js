{{flutter_js}}
{{flutter_build_config}}

// Multi-view mode: one Flutter engine, one view per <div data-demo="...">.
// The Dart side (lib/main.dart) picks the demo from the view's initial data.
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    const engine = await engineInitializer.initializeEngine({
      multiViewEnabled: true,
    });
    const app = await engine.runApp();
    for (const host of document.querySelectorAll('[data-demo]')) {
      app.addView({
        hostElement: host,
        initialData: { demo: host.dataset.demo },
      });
      host.classList.add('is-ready');
    }
  },
});
