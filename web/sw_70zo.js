// Service worker de 70zo: guarda la app en el navegador para que abra
// rápido y funcione sin internet (los datos ya viven en el navegador).
//
// - Archivos de la app (misma dirección): primero internet, para tener
//   siempre la última versión; si no hay internet o tarda mucho, la copia
//   guardada.
// - Letras e imágenes de Google (fonts.gstatic.com, www.gstatic.com):
//   primero la copia guardada (nunca cambian).
// - Google Drive, el ingreso con Google y todo lo demás: pasa directo, sin
//   guardar nada.

const CACHE = '70zo-app-v2';
const CACHE_GOOGLE = '70zo-google-v1';
const ESPERA_RED_MS = 4000;

const ESENCIALES = [
  './',
  'index.html',
  'manifest.json',
  'flutter_bootstrap.js',
  'favicon.png',
  'icons/Icon-192.png',
  'icons/logo-carga.png',
];

const HOSTS_GOOGLE_ESTATICOS = [
  'fonts.gstatic.com',
  'fonts.googleapis.com',
  'www.gstatic.com',
];

self.addEventListener('install', (evento) => {
  evento.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.all(
        ESENCIALES.map((ruta) => cache.add(ruta).catch(() => {})),
      ),
    ),
  );
  self.skipWaiting();
});

self.addEventListener('activate', (evento) => {
  evento.waitUntil(
    caches
      .keys()
      .then((nombres) =>
        Promise.all(
          nombres
            .filter((n) => n.startsWith('70zo-') && n !== CACHE && n !== CACHE_GOOGLE)
            .map((n) => caches.delete(n)),
        ),
      )
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET') return;
  if (pedido.headers.has('range')) return;

  const url = new URL(pedido.url);

  if (url.origin === self.location.origin) {
    // El propio service worker nunca se guarda.
    if (url.pathname.endsWith('/sw_70zo.js')) return;
    evento.respondWith(primeroLaRed(pedido));
    return;
  }

  if (HOSTS_GOOGLE_ESTATICOS.includes(url.hostname)) {
    evento.respondWith(primeroLaCopia(pedido));
  }
  // Lo demás (Drive, ingreso con Google, fotos) va directo a internet.
});

async function primeroLaRed(pedido) {
  const cache = await caches.open(CACHE);
  const clave = pedido.mode === 'navigate' ? 'index.html' : pedido;

  // Siempre se pregunta al servidor si hay versión nueva (sin usar la copia
  // vieja del navegador); si no cambió, responde rápido sin bajarla otra vez.
  const desdeRed = fetch(
    new Request(pedido.url, { cache: 'no-cache', credentials: 'same-origin' }),
  )
    .then((respuesta) => {
      if (respuesta && respuesta.ok) {
        cache.put(clave, respuesta.clone()).catch(() => {});
      }
      return respuesta;
    });

  const guardada = await cache.match(clave, { ignoreSearch: pedido.mode === 'navigate' });

  if (!guardada) {
    try {
      return await desdeRed;
    } catch (error) {
      if (pedido.mode === 'navigate') {
        const inicio = (await cache.match('index.html')) || (await cache.match('./'));
        if (inicio) return inicio;
      }
      throw error;
    }
  }

  // Hay copia: se espera la red un rato; si tarda o falla, va la copia.
  const tiempo = new Promise((resolver) =>
    setTimeout(() => resolver(null), ESPERA_RED_MS),
  );
  try {
    const respuesta = await Promise.race([desdeRed, tiempo]);
    if (respuesta && (respuesta.ok || respuesta.type === 'opaqueredirect')) {
      return respuesta;
    }
  } catch (_) {
    // Sin internet: se usa la copia.
  }
  desdeRed.catch(() => {});
  return guardada;
}

async function primeroLaCopia(pedido) {
  const cache = await caches.open(CACHE_GOOGLE);
  const guardada = await cache.match(pedido);
  if (guardada) return guardada;
  const respuesta = await fetch(pedido);
  if (respuesta && (respuesta.ok || respuesta.type === 'opaque')) {
    cache.put(pedido, respuesta.clone()).catch(() => {});
  }
  return respuesta;
}
