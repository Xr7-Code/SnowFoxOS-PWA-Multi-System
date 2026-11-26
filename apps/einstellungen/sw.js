// Service Worker für SnowFox · Einstellungen
// Scope: nur diese App. Core-Assets werden aus ../../core geladen.
const CACHE = "snowfox-einstellungen-v1.0.0";
const SHELL = [
  "./",
  "index.html",
  "manifest.webmanifest",
  "../../core/index.html",
  "../../core/css/tokens.css",
  "../../core/css/base.css",
  "../../core/css/shell.css",
  "../../core/css/components.css",
  "../../core/css/apps.css",
  "../../core/js/main.js",
  "../../core/js/core/util.js",
  "../../core/js/core/store.js",
  "../../core/js/core/db.js",
  "../../core/js/core/theme.js",
  "../../core/js/core/ui.js",
  "../../core/js/core/icons.js",
  "../../core/js/core/router.js",
  "../../core/js/core/yt.js",
  "../../core/js/core/playlists.js",
  "../../core/js/core/player.js",
  "../../core/js/core/palette.js",
  "../../core/js/core/backup.js",
  "../../core/js/apps/index.js",
  "../../core/js/apps/helpers.js",
  "../../core/js/apps/einstellungen.js",
  "../../core/data/music.js",
  "../../core/data/videos.js",
  "../../core/data/channels.js",
  "../../core/data/decks.js",
  "../../core/data/tips.js",
  "../../core/assets/fonts/InterVariable.woff2",
  "../../core/assets/fonts/JetBrainsMono-Regular.woff2",
  "../../core/assets/img/fox.png",
  "../../core/icons/apps/einstellungen-192.png"
];

self.addEventListener("install", (e) => {
  e.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.allSettled(SHELL.map((url) => cache.add(url)))
    )
  );
  self.skipWaiting();
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("message", (e) => {
  if (e.data?.type === "SKIP_WAITING") self.skipWaiting();
});

self.addEventListener("fetch", (e) => {
  if (e.request.method !== "GET") return;
  const url = new URL(e.request.url);
  if (url.origin !== self.location.origin) return;
  e.respondWith(
    caches.match(e.request).then((cached) => {
      if (cached) return cached;
      return fetch(e.request).then((res) => {
        if (res.ok) caches.open(CACHE).then((c) => c.put(e.request, res.clone())).catch(() => {});
        return res;
      }).catch(async () => {
        const c = await caches.open(CACHE);
        return (await c.match(e.request)) || (await c.match("index.html")) || Response.error();
      });
    })
  );
});
