# 70zo · Módulo 1: Núcleo

Base de la app: tema oscuro, navegación, base de datos local que funciona sin internet (lista para sincronizar más adelante), bitácora de acciones y ajustes de la discoteca.

## 1. Requisitos en Windows (Módulo 0)

Haz esto una sola vez:

1. **Flutter**: descárgalo de flutter.dev (sección "Get started" → Windows), descomprímelo en `C:\src\flutter` y agrega `C:\src\flutter\bin` a la variable de entorno PATH.
2. **Git para Windows**: git-scm.com.
3. **Android Studio**: instálalo y, desde su asistente, instala el Android SDK y crea un emulador (Device Manager).
4. **Visual Studio 2022 Community** (no VS Code) con la carga de trabajo **"Desarrollo para el escritorio con C++"**. Es necesario para correr la app en Windows.
5. **Modo de desarrollador de Windows**: abre PowerShell y ejecuta `start ms-settings:developers`, luego actívalo. Flutter lo necesita para los complementos de la base de datos.
6. Abre una PowerShell nueva y ejecuta `flutter doctor --android-licenses` (acepta todo) y luego `flutter doctor`. Todo debe salir en verde excepto, si quieres, Chrome.

## 2. Instalar el proyecto

1. Descomprime esta carpeta (por ejemplo en Descargas).
2. Abre PowerShell dentro de la carpeta descomprimida y ejecuta:

   ```
   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
   ```

   El script crea el proyecto en `C:\Users\<tu usuario>\proyectos\app70zo`, instala las dependencias, copia el código, genera la base de datos y corre las pruebas. Tarda unos minutos la primera vez.

3. Abre la app:

   ```
   cd $HOME\proyectos\app70zo
   flutter run -d windows
   ```

   O con el emulador de Android abierto (o un celular conectado por USB con depuración activada): `flutter run`.

4. Guarda el proyecto en Git:

   ```
   git init
   git add .
   git commit -m "Modulo 1: Nucleo"
   ```

## 3. Cómo saber que el Módulo 1 está terminado

- [ ] La app abre en **Inicio** con "Mi discoteca" y el nombre de la noche actual (por ejemplo, "Noche del viernes 23 de octubre").
- [ ] En **Más → Ajustes**, cambias el nombre de la discoteca y se ve en Inicio.
- [ ] Cambias la **hora de corte**. Si son, por ejemplo, las 2 a. m. y el corte es a las 6, Inicio muestra la noche del día anterior.
- [ ] Agregas un método de pago (por ejemplo, Daviplata) y desactivas otro.
- [ ] Intentas agregar "nequi" (repetido): la app avisa que ya existe.
- [ ] Intentas desactivar todos los métodos: la app no deja quitar el último.
- [ ] En **Más → Bitácora** aparece cada uno de esos cambios con fecha y hora.
- [ ] Cierras la app, la abres sin internet y todo sigue guardado.

## 4. Estructura

```
lib/
  main.dart                 Arranque
  app.dart                  Tema, idioma y rutas
  core/                     Lo que usan todos los módulos
    database/               Base de datos (tablas, IDs, datos iniciales)
    bitacora/               Registro de acciones
    router/                 Navegación y barra inferior / menú lateral
    theme/                  Colores y tema oscuro
    utils/                  Jornadas (noche que cruza la medianoche) y pesos
    widgets/                Diálogos, avisos y pantalla temporal
  features/                 Un folder por módulo
    inicio/  ajustes/  bitacora/  mas/
test/                       Pruebas de jornadas y formato de pesos
```

## 5. Decisiones del Núcleo

- **Sin internet primero**: todo se guarda en el dispositivo (Drift + SQLite).
- **Lista para sincronizar**: cada registro tiene ID único (UUID), fechas de creación y modificación, borrado lógico y marca de pendiente por subir.
- **Bitácora en la misma transacción**: ningún cambio queda sin su registro.
- **Jornadas**: la hora de corte (por defecto 6:00 a. m.) define a qué noche pertenece cada movimiento.
- **Pantallas anchas**: en Windows o tablet el menú pasa al costado izquierdo.

Si cambias tablas en `lib/core/database/tablas.dart`, vuelve a generar el código con:

```
dart run build_runner build --delete-conflicting-outputs
```
