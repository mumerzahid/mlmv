{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  onEntrypointLoaded: function (engineInitializer) {
    engineInitializer.initializeEngine().then(function (appRunner) {
      const splash = document.getElementById("splash");
      if (splash) splash.remove();
      appRunner.runApp();
    });
  },
});
