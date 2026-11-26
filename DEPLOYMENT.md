# SnowFox · Separate-PWA-Deployment

## Verzeichnisstruktur

```
/var/www/snowfox/          ← Webroot (oder GitHub Pages / Netlify)
  index.html               ← Launcher: alle Apps als Kacheln
  build-apps.sh            ← Skript zum Neubauen der App-Shells
  core/                    ← Die SnowFox Komplett-Suite (Original)
    index.html
    js/
    css/
    data/
    assets/
    icons/
    manifest.webmanifest
    sw.js
  apps/
    musik/                 ← Eigenständige Musik-PWA
      index.html
      manifest.webmanifest
      sw.js
    notizen/               ← Eigenständige Notizen-PWA
    aufgaben/
    fokus/
    ...
```

## Lokal testen

```bash
# Python (überall verfügbar)
cd /var/www/snowfox
python3 -m http.server 8080

# Dann im Browser:
#   http://localhost:8080/          ← Launcher
#   http://localhost:8080/core/     ← Komplett-Suite
#   http://localhost:8080/apps/musik/  ← Musik-PWA
```

> ⚠️ Wichtig: PWAs funktionieren nur über HTTP/HTTPS, nicht via file:///

## Auf dem Handy installieren

1. Öffne z.B. `https://deine-domain.de/apps/notizen/` in Chrome (Android) oder Safari (iOS)
2. Android: Menü → "Zum Startbildschirm hinzufügen" oder Banner folgen
3. iOS: Teilen → "Zum Home-Bildschirm"
4. Jede App erscheint als eigenständiges Icon mit eigenem Namen

## Hosting-Optionen (kostenlos)

| Dienst | Deployment | HTTPS |
|--------|-----------|-------|
| **Netlify** | `netlify deploy` / Drag & Drop | ✓ automatisch |
| **GitHub Pages** | `git push` | ✓ automatisch |
| **Cloudflare Pages** | `git push` | ✓ automatisch |
| **Eigener Server** | nginx / Caddy | Let's Encrypt |

## Daten-Sharing zwischen Apps

Alle Apps teilen denselben localStorage / IndexedDB-Bucket,
solange sie auf **derselben Origin** (Domain) laufen.

Beispiel:
- `https://snowfox.example.com/apps/notizen/` → Notizen werden in `notizen`-Key gespeichert
- `https://snowfox.example.com/apps/aufgaben/` → liest Aufgaben aus `tasks`-Key
- Beide können gleichzeitig auf den Store zugreifen ✓

Achtung: Verschiedene Domains (z.B. `notizen.example.com` vs `aufgaben.example.com`)
haben **getrennte** Stores. Dann wäre ein gemeinsamer Sync-Layer nötig.

## Apps neu bauen nach Änderungen

```bash
bash build-apps.sh
```

Das Skript überschreibt alle `apps/*/index.html`, `manifest.webmanifest` und `sw.js`.
Eigene Anpassungen dort gehen verloren – besser in `core/` vornehmen.
