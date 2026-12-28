// Everything is in the page itself, so offline use needs only the page and its icon.
const CACHE = 'unfold-6f589a216406';
const HOME = new URL('./', self.registration.scope).href;
// "no-cache" asks the server whether the copy just loaded is current instead of loading it twice.
self.addEventListener('install', (e) => e.waitUntil(caches.open(CACHE)
  .then((c) => c.addAll(['./', 'manifest.webmanifest', 'icon-180.png', 'icon-512.png'].map((f) => new Request(f, { cache: 'no-cache' })))).then(() => self.skipWaiting())));
self.addEventListener('activate', (e) => e.waitUntil(caches.keys()
  .then((keys) => Promise.all(keys.filter((k) => k.startsWith('unfold-') && k !== CACHE).map((k) => caches.delete(k))))
  .then(() => self.clients.claim())));
self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET') return;
  const url = e.request.url.split(/[?#]/)[0];
  const home = url === HOME || url === HOME + 'index.html';
  e.respondWith(caches.open(CACHE).then((c) => c.match(home ? HOME : e.request, { ignoreSearch: true })).then((r) => r || fetch(e.request)));
});
