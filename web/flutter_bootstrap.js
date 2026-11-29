{{flutter_js}}
{{flutter_build_config}}

// Arranque de 70zo en el navegador.
//
// No se usa el "service worker" de Flutter: la app trae el suyo
// (sw_70zo.js, registrado en index.html), que la deja abrir sin internet.

(function () {
  function quitarCarga() {
    var carga = document.getElementById('cargando');
    if (!carga) return;
    carga.classList.add('oculto');
    setTimeout(function () { carga.remove(); }, 400);
  }

  // Flutter avisa cuando ya dibujó la primera pantalla.
  window.addEventListener('flutter-first-frame', quitarCarga, { once: true });

  _flutter.loader.load({
    onEntrypointLoaded: async function (engineInitializer) {
      var appRunner = await engineInitializer.initializeEngine();
      await appRunner.runApp();
      // Por si el aviso de la primera pantalla no llega.
      setTimeout(quitarCarga, 1500);
    },
  });
})();
