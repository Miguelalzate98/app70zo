#!/usr/bin/env bash
# Completa la versión web de 70zo después de "flutter build web".
#
# La base de datos del navegador necesita dos archivos que Flutter no
# genera solo:
#   - sqlite3.wasm: SQLite para el navegador. Se baja de la página oficial
#     del paquete sqlite3, en la MISMA versión que usa la app
#     (pubspec.lock), y se comprueba con la huella que trae el paquete.
#   - drift_worker.js: el ayudante de drift, compilado desde
#     tool/web/drift_worker.dart con la misma versión de drift.
#
# Uso (lo ejecuta la publicación automática en Codemagic):
#   bash tool/web/preparar_web.sh build/web
set -euo pipefail

DESTINO="${1:-build/web}"
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$RAIZ"

if [ ! -f "$DESTINO/index.html" ]; then
  echo "No está la web compilada en $DESTINO. Primero: flutter build web" >&2
  exit 1
fi

# Carpeta del paquete sqlite3 que usa la app (según .dart_tool).
RAIZ_SQLITE3="$(python3 - <<'PY'
import json, urllib.parse, urllib.request, os
with open('.dart_tool/package_config.json') as f:
    config = json.load(f)
for paquete in config['packages']:
    if paquete['name'] == 'sqlite3':
        uri = paquete['rootUri']
        if uri.startswith('file://'):
            print(urllib.request.url2pathname(urllib.parse.urlparse(uri).path))
        else:
            print(os.path.normpath(os.path.join('.dart_tool', uri)))
        break
PY
)"
HUELLAS="$RAIZ_SQLITE3/lib/src/hook/asset_hashes.dart"
if [ ! -f "$HUELLAS" ]; then
  echo "No se encontró $HUELLAS" >&2
  exit 1
fi

ETIQUETA="$(sed -n "s/^const String? releaseTag = '\(.*\)';/\1/p" "$HUELLAS")"
HUELLA="$(sed -n "s/^ *'sqlite3.wasm': '\([0-9a-f]*\)',/\1/p" "$HUELLAS")"
if [ -z "$ETIQUETA" ] || [ -z "$HUELLA" ]; then
  echo "No se pudo leer la versión o la huella de sqlite3.wasm en $HUELLAS" >&2
  exit 1
fi

echo "Bajando sqlite3.wasm ($ETIQUETA)..."
curl -fsSL --retry 3 -o "$DESTINO/sqlite3.wasm" \
  "https://github.com/simolus3/sqlite3.dart/releases/download/$ETIQUETA/sqlite3.wasm"
echo "$HUELLA  $DESTINO/sqlite3.wasm" | sha256sum -c -

echo "Compilando drift_worker.js..."
dart compile js -O4 -o "$DESTINO/drift_worker.js" tool/web/drift_worker.dart
rm -f "$DESTINO/drift_worker.js.deps" "$DESTINO/drift_worker.js.map"

echo "Listo: $DESTINO tiene sqlite3.wasm y drift_worker.js"
