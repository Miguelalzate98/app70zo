# 70zo · App de inventario para la discoteca

Android y iPhone · Flutter · Funciona sin internet.

## Módulos terminados

| Módulo | Qué hace |
|---|---|
| 1 · Núcleo | Tema oscuro, navegación, base de datos local, bitácora y ajustes (nombre, hora de corte, métodos de pago) |
| 2 · Acceso | Usuarios administrador y empleado, ingreso con PIN, permisos y bloqueo automático |

## Instalar una actualización

Descomprime el zip del módulo y, en la terminal de Android Studio:

```
cd $HOME\Downloads\70zo-modulo-2
powershell -ExecutionPolicy Bypass -File .\actualizar.ps1
```

El script guarda la versión anterior en Git, copia el código nuevo, regenera la base de datos, revisa y prueba. Luego dale **Run** con tu celular seleccionado.

## Cómo saber que el Módulo 2 está terminado

- [ ] La primera vez, la app pide **crear el administrador** (nombre y PIN de 4 números).
- [ ] No acepta PIN como 1234, 0000 o PIN que no coinciden.
- [ ] En **Más → Usuarios**, agregas un empleado con su PIN.
- [ ] **Más → Cerrar sesión** vuelve a la pantalla de PIN, con los dos usuarios para elegir.
- [ ] Entras como empleado: en **Más** no aparecen Usuarios, Ajustes ni Bitácora, e Inicio no muestra la actividad.
- [ ] Marcas un PIN equivocado 5 veces: la app bloquea el ingreso 30 segundos.
- [ ] Como administrador, cambias el PIN del empleado y lo conviertes en administrador y otra vez en empleado.
- [ ] Intentas desactivarte siendo el único administrador: la app no lo permite.
- [ ] Desactivas al empleado: ya no aparece en la pantalla de PIN.
- [ ] Dejas la app en segundo plano más de 2 minutos: al volver pide el PIN.
- [ ] En **Bitácora** aparece quién hizo cada cosa, incluidos los ingresos y los PIN incorrectos.

## Permisos

| Acción | Administrador | Empleado |
|---|---|---|
| Ver Inicio, Inventario y Cierre | Sí | Sí |
| Ajustes, usuarios y bitácora | Sí | No |
| Ver costos, cambiar precios y corregir cierres (módulos siguientes) | Sí | No |

## Estructura

```
lib/
  main.dart, app.dart       Arranque, tema, idioma y bloqueo automático
  core/                     Base de datos, bitácora, navegación, tema, utilidades
  features/
    acceso/                 Usuarios, PIN, sesión y permisos (Módulo 2)
    ajustes/  bitacora/  inicio/  mas/
test/                       Pruebas de jornadas, pesos y PIN
```

## Notas técnicas

- El PIN nunca se guarda tal cual, solo su huella (SHA-256 con sal).
- La base de datos está en la versión 2. Al actualizar desde el Módulo 1 se agrega la tabla de usuarios sin perder los ajustes.
- Si cambias tablas en `lib/core/database/tablas.dart`, vuelve a generar el código con `dart run build_runner build --delete-conflicting-outputs`.
