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
- `.github/workflows/web.yml`: revisa, prueba, compila y publica.
- `firebase.json`: configuración de Firebase Hosting.

## Publicación

Cada vez que se suben cambios a `main` en GitHub, la acción **Web 70zo**
compila la web y la publica en Firebase Hosting.

Configuración (una sola vez):

1. En https://console.firebase.google.com, **Agregar proyecto** y elegir el
   proyecto de Google Cloud de 70zo (el mismo del ingreso con Google).
2. En Firebase: **Hosting → Comenzar** (se pueden saltar los pasos de la
   terminal).
3. En Firebase: **Configuración del proyecto → Cuentas de servicio →
   Generar nueva clave privada**. Se descarga un archivo `.json`.
4. En GitHub, en el repositorio: **Settings → Secrets and variables →
   Actions → New repository secret**. Nombre: `FIREBASE_SERVICE_ACCOUNT`.
   Valor: todo el contenido del archivo `.json`.
5. En https://console.cloud.google.com → **APIs y servicios → Credenciales**
   → el cliente web de 70zo → **Orígenes autorizados de JavaScript**:
   agregar `https://ID-DEL-PROYECTO.web.app` y
   `https://ID-DEL-PROYECTO.firebaseapp.com`.
6. En GitHub → **Actions → Web 70zo → Run workflow**.

La dirección queda en `https://ID-DEL-PROYECTO.web.app`.

## Instalar

- Android o computador (Chrome/Edge): abrir la dirección y tocar
  **Instalar** (o en el menú: **Instalar 70zo** / **Crear acceso directo**).
- iPhone o iPad (Safari): **Compartir → Agregar a pantalla de inicio**.
