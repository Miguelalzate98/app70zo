# 70zo en el navegador (versión web instalable)

70zo es la misma app en Android, iPhone/iPad y el navegador. El código es
uno solo: lo único que cambia entre plataformas está en
`lib/core/plataforma/`, con una versión para el celular (`*_io.dart`) y otra
para el navegador (`*_web.dart`). Flutter elige sola la que corresponde.

| Qué                         | Celular y tableta                  | Navegador                                   |
|-----------------------------|------------------------------------|---------------------------------------------|
| Base de datos               | `db_70zo.sqlite`                   | SQLite en el navegador (`sqlite3.wasm`)     |
| Cuenta, huella, avisos      | `cuenta.json`, `bloqueo.json`...   | Almacenamiento del navegador                |
| Respaldos del dispositivo   | Carpeta `respaldos`                | IndexedDB del navegador                     |
| Compartir PDF/Excel/respaldo| Menú Compartir                     | Menú Compartir o descarga                   |
| Entrar con Google           | Ventana de cuentas del celular     | Una ventana de Google (cuenta y permiso)    |
| Guardado en Google Drive    | Igual                              | Igual (el permiso dura 1 hora; después se toca "Guardar ahora") |
| Huella o rostro             | Sí                                 | No aplica                                   |
| Avisos de noche sin cerrar  | Sí                                 | No (sí se eligen los días que abre)         |

Los datos de todos los dispositivos se juntan por Google Drive, igual que
entre el celular y el iPad.

## Archivos de la versión web

- `web/index.html`, `web/manifest.json`, `web/icons/`: la página y lo que
  hace que el navegador ofrezca "Instalar".
- `web/flutter_bootstrap.js`: arranque, con pantalla de carga.
- `web/sw_70zo.js`: guarda la app en el navegador para que abra sin internet.
- `tool/web/drift_worker.dart` y `tool/web/preparar_web.sh`: agregan a la web
  compilada `drift_worker.js` y `sqlite3.wasm` (la versión exacta que usa la
  app, comprobada con su huella).
- `tool/web/github_pages.yml`: la publicación automática en GitHub Pages. En
  GitHub va en `.github/workflows/web.yml`.
- `firebase.json`: para publicar en Firebase Hosting más adelante, si se
  quiere.

## Publicación (GitHub Pages)

Cada vez que se suben cambios a `main`, GitHub revisa el código, corre las
pruebas, compila la web y la publica en
`https://miguelalzate98.github.io/app70zo/`.

Configuración (una sola vez, desde la página de GitHub):

1. El repositorio debe ser público (GitHub Pages gratis solo funciona así).
   Las llaves de firma y `key.properties` nunca se suben (están en
   `.gitignore`).
2. **Settings → Pages → Source: GitHub Actions**.
3. **Add file → Create new file**, nombre `.github/workflows/web.yml`, y pegar
   el contenido de `tool/web/github_pages.yml`. **Commit changes**.
4. Esperar a que termine en la pestaña **Actions** (unos 5 a 10 minutos).
5. En https://console.cloud.google.com → **APIs y servicios → Credenciales**
   → el cliente web de 70zo → **Orígenes autorizados de JavaScript**:
   agregar `https://miguelalzate98.github.io`.
6. Después de crear el archivo en GitHub, en Android Studio hacer
   **Git → Pull** para traerlo al PC.

## Instalar

- Android o computador (Chrome/Edge): abrir la dirección y tocar
  **Instalar** (o en el menú: **Instalar 70zo** / **Crear acceso directo**).
- iPhone o iPad (Safari): **Compartir → Agregar a pantalla de inicio**.
