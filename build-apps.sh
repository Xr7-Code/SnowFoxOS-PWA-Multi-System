#!/usr/bin/env bash
# Generiert für jede App eine eigenständige PWA-Shell.
# Alle Apps teilen den Core über ../../core/.
# Deployment-Ziel: statischer Webserver, z.B.:
#   /var/www/snowfox/
#     core/        <- das bestehende Ökosystem (wird auch standalone serviert)
#     apps/musik/  <- eigenständige Musik-PWA
#     apps/notizen/
#     ...
#
# Jede App bekommt:
#   index.html         — eigenständige HTML-Shell
#   manifest.webmanifest
#   sw.js              — eigener Service Worker (scope auf diese App begrenzt)

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPS_DIR="$SCRIPT_DIR/apps"
CORE="../../core"   # relativ aus apps/<id>/

declare -A APP_NAME=(
  [musik]="Musik"
  [videos]="Videos"
  [mediathek]="Mediathek"
  [notizen]="Notizen"
  [aufgaben]="Aufgaben"
  [fokus]="Fokus"
  [wissen]="Wissen"
  [reader]="Reader"
  [werkzeuge]="Werkzeuge"
  [ablage]="Ablage"
  [einstellungen]="Einstellungen"
)

declare -A APP_DESC=(
  [musik]="Mixes, Radio und YouTube Music"
  [videos]="Kuratierte Videos und Suche"
  [mediathek]="Gespeichertes, Verlauf und Playlists"
  [notizen]="Denken und Schreiben"
  [aufgaben]="Aufgaben planen und erledigen"
  [fokus]="Pomodoro-Timer und Klangkulisse"
  [wissen]="Karteikarten und Spaced Repetition"
  [reader]="Artikel offline lesen"
  [werkzeuge]="Kleine Helfer für den Alltag"
  [ablage]="Lokale Dateien speichern"
  [einstellungen]="Design, Daten und App-Verwaltung"
)

declare -A APP_PATH=(
  [musik]="/musik"
  [videos]="/videos"
  [mediathek]="/mediathek"
  [notizen]="/notizen"
  [aufgaben]="/aufgaben"
  [fokus]="/fokus"
  [wissen]="/wissen"
  [reader]="/reader"
  [werkzeuge]="/werkzeuge"
  [ablage]="/ablage"
  [einstellungen]="/einstellungen"
)

declare -A APP_COLOR=(
  [musik]="#15161A"
  [videos]="#15161A"
  [mediathek]="#15161A"
  [notizen]="#15161A"
  [aufgaben]="#15161A"
  [fokus]="#15161A"
  [wissen]="#15161A"
  [reader]="#15161A"
  [werkzeuge]="#15161A"
  [ablage]="#15161A"
  [einstellungen]="#15161A"
)

declare -A APP_CATEGORIES=(
  [musik]="entertainment,music"
  [videos]="entertainment,education"
  [mediathek]="entertainment"
  [notizen]="productivity"
  [aufgaben]="productivity"
  [fokus]="productivity"
  [wissen]="education"
  [reader]="news,education"
  [werkzeuge]="utilities"
  [ablage]="utilities"
  [einstellungen]="utilities"
)

for APP_ID in "${!APP_NAME[@]}"; do
  NAME="${APP_NAME[$APP_ID]}"
  DESC="${APP_DESC[$APP_ID]}"
  ROUTE="${APP_PATH[$APP_ID]}"
  COLOR="${APP_COLOR[$APP_ID]}"
  CATS="${APP_CATEGORIES[$APP_ID]}"
  DIR="$APPS_DIR/$APP_ID"
  mkdir -p "$DIR"
  CACHE_KEY="snowfox-${APP_ID}-v1.0.0"

  # ---- manifest.webmanifest ----
  cat > "$DIR/manifest.webmanifest" << MANIFEST
{
  "id": "./",
  "name": "SnowFox · ${NAME}",
  "short_name": "${NAME}",
  "description": "${DESC}",
  "lang": "de",
  "dir": "ltr",
  "start_url": "./#${ROUTE}",
  "scope": "./",
  "display": "standalone",
  "display_override": ["standalone", "minimal-ui"],
  "orientation": "any",
  "background_color": "${COLOR}",
  "theme_color": "${COLOR}",
  "categories": ["${CATS//,/\",\"}" ],
  "prefer_related_applications": false,
  "icons": [
    { "src": "${CORE}/icons/apps/${APP_ID}-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any" },
    { "src": "${CORE}/icons/apps/${APP_ID}-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any" },
    { "src": "${CORE}/icons/apps/${APP_ID}-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ]
}
MANIFEST

  # ---- sw.js ----
  cat > "$DIR/sw.js" << SWJS
// Service Worker für SnowFox · ${NAME}
// Scope: nur diese App. Core-Assets werden aus ../../core geladen.
const CACHE = "${CACHE_KEY}";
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
  "../../core/js/apps/${APP_ID}.js",
  "../../core/data/music.js",
  "../../core/data/videos.js",
  "../../core/data/channels.js",
  "../../core/data/decks.js",
  "../../core/data/tips.js",
  "../../core/assets/fonts/InterVariable.woff2",
  "../../core/assets/fonts/JetBrainsMono-Regular.woff2",
  "../../core/assets/img/fox.png",
  "../../core/icons/apps/${APP_ID}-192.png"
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
SWJS

  # ---- index.html ----
  cat > "$DIR/index.html" << HTML
<!doctype html>
<html lang="de" data-theme="night">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
  <title>SnowFox · ${NAME}</title>
  <meta name="description" content="${DESC}">
  <meta name="application-name" content="SnowFox ${NAME}">
  <meta name="theme-color" content="${COLOR}">
  <meta name="color-scheme" content="dark light">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="default">
  <meta name="apple-mobile-web-app-title" content="${NAME}">
  <meta name="format-detection" content="telephone=no">
  <link rel="manifest" href="manifest.webmanifest">
  <link rel="icon" href="${CORE}/icons/apps/${APP_ID}-96.png">
  <link rel="apple-touch-icon" href="${CORE}/icons/apps/${APP_ID}-192.png">
  <meta property="og:title" content="SnowFox · ${NAME}">
  <meta property="og:description" content="${DESC}">
  <link rel="preload" href="${CORE}/assets/fonts/InterVariable.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="${CORE}/assets/fonts/JetBrainsMono-Regular.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="stylesheet" href="${CORE}/css/tokens.css">
  <link rel="stylesheet" href="${CORE}/css/base.css">
  <link rel="stylesheet" href="${CORE}/css/shell.css">
  <link rel="stylesheet" href="${CORE}/css/components.css">
  <link rel="stylesheet" href="${CORE}/css/apps.css">
  <!-- App-Override: diese PWA öffnet direkt auf ${ROUTE} -->
  <script>
    if (!location.hash || location.hash === "#") {
      history.replaceState(null, "", "#${ROUTE}");
    }
  </script>
</head>
<body>
  <div class="app-shell">
    <aside class="sidebar" id="sidebar" aria-label="Seitennavigation">
      <a class="brand" href="#${ROUTE}" aria-label="SnowFox ${NAME}">
        <span class="brand-mark"><img src="${CORE}/assets/img/fox.png" alt="" width="30" height="27"></span>
        <span class="brand-text">
          <span class="brand-name">SNOWFOX</span>
          <span class="brand-sub">${NAME}</span>
        </span>
      </a>
      <nav class="nav" id="sidebar-nav" aria-label="Apps"></nav>
      <div class="sidebar-foot">
        <div class="storage-mini">
          <div class="storage-mini-head"><span>Speicher</span><span id="storage-mini-value">–</span></div>
          <div class="storage-mini-bar"><span id="storage-mini-bar" style="width:0%"></span></div>
        </div>
        <a class="sidebar-profile" href="#/einstellungen">
          <span class="avatar">SF</span>
          <span class="who"><strong>Lokal</strong><span>Kein Konto</span></span>
          <span id="profile-chevron" aria-hidden="true"></span>
        </a>
      </div>
    </aside>
    <div class="drawer-backdrop" id="drawer-backdrop" aria-hidden="true"></div>
    <div class="main">
      <header class="topbar">
        <button class="icon-btn menu-btn" id="menu-btn" type="button" aria-label="Navigation öffnen" aria-expanded="false" aria-controls="sidebar"></button>
        <div class="crumbs">
          <span class="crumb-app" id="crumb-app">${NAME}</span>
          <span class="crumb-sub" id="crumb-sub"></span>
        </div>
        <button class="search-trigger" id="search-trigger" type="button" data-open-palette aria-label="Befehlspalette öffnen"></button>
        <div class="topbar-actions">
          <span class="net-pill hidden" id="net-pill" role="status">offline</span>
          <button class="btn btn-sm btn-primary install-btn hidden" id="install-btn" type="button"></button>
          <button class="icon-btn" id="theme-btn" type="button" aria-label="Design wechseln" title="Design wechseln"></button>
          <span class="clock-top" id="clock-top" aria-label="Uhrzeit"></span>
          <a class="icon-btn" id="settings-btn" href="#/einstellungen" aria-label="Einstellungen" title="Einstellungen"></a>
        </div>
      </header>
      <main class="view" id="view" tabindex="-1"></main>
    </div>
  </div>
  <nav class="mobile-nav" id="mobile-nav" aria-label="Hauptnavigation"></nav>
  <dialog id="modal"></dialog>
  <div id="toasts" aria-live="polite" aria-atomic="false"></div>
  <noscript><p style="padding:40px;font-family:monospace">SnowFox braucht JavaScript.</p></noscript>
  <script type="module" src="${CORE}/js/main.js"></script>
  <script>
    if ("serviceWorker" in navigator) {
      window.addEventListener("load", () =>
        navigator.serviceWorker.register("./sw.js")
          .catch((err) => console.warn("[${NAME}] SW-Fehler:", err))
      );
    }
  </script>
</body>
</html>
HTML

  echo "✓ $APP_ID → $DIR"
done

echo ""
echo "Alle Apps generiert. Deployment-Hinweis:"
echo "  Lege 'core/' und 'apps/' nebeneinander auf deinem Webserver ab."
echo "  Jede App ist unter /apps/<id>/ erreichbar und kann separat installiert werden."
