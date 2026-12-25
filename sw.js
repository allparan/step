// Offline support for the self-hosted version: everything is cached on first visit.
// index.html is left out: some hosts redirect it, and a redirected copy cannot answer a navigation.
const CACHE = 'stepview-1777859741';
const FILES = ['./', 'style.css', 'app.js', 'converter.worker.js', 'stepconv.js', 'stepconv.wasm', 'sample.stp',
  'licenses.txt', 'manifest.webmanifest', 'icon-180.png', 'icon-512.png'];
self.addEventListener('install', (e) => e.waitUntil(caches.open(CACHE)
  .then((c) => c.addAll(FILES.map((f) => new Request(f, { cache: 'reload' })))).then(() => self.skipWaiting())));
self.addEventListener('activate', (e) => e.waitUntil(caches.keys()
  .then((keys) => Promise.all(keys.filter((k) => k.startsWith('stepview-') && k !== CACHE).map((k) => caches.delete(k))))
  .then(() => self.clients.claim())));
const HOME = new URL('./', self.registration.scope).href;
self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET') return;
  const url = e.request.url.split(/[?#]/)[0];
  const home = url === HOME || url === HOME + 'index.html';
  e.respondWith(caches.open(CACHE).then((c) => c.match(home ? HOME : e.request, { ignoreSearch: true })).then((r) => r || fetch(e.request)));
});
