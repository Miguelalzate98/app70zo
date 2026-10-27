# 70zo · App de inventario para la discoteca

Android y iPhone · Flutter · Funciona sin internet.

## Módulos terminados

| Módulo | Qué hace |
|---|---|
| 1 · Núcleo | Tema oscuro, navegación, base de datos local, bitácora y ajustes |
| 2 · Acceso | Usuarios administrador y empleado, ingreso con PIN, permisos y bloqueo automático |
| 3 · Productos e inventario inicial | Categorías, productos con precios, libro de movimientos, conteo de inventario y resumen en Inicio |

## Instalar una actualización

Descomprime el zip y, en la terminal de Android Studio:

```
cd $HOME\Downloads\70zo-modulo-3
powershell -ExecutionPolicy Bypass -File .\actualizar.ps1
```

El script guarda la versión anterior en Git, copia el código nuevo, regenera la base de datos, revisa y prueba. Luego dale **Run** con tu celular seleccionado. No se pierde nada de lo que ya tienes guardado en el celular.

## Cómo saber que el Módulo 2 está terminado

- [ ] La primera vez, la app pide crear el administrador (nombre y PIN de 4 números).
- [ ] No acepta PIN como 1234 o 0000.
- [ ] En **Más → Usuarios** agregas un empleado; con **Cerrar sesión** aparecen los dos para elegir.
- [ ] El empleado no ve Usuarios, Ajustes, Bitácora, precios ni costos.
- [ ] 5 PIN equivocados bloquean el ingreso 30 segundos.
- [ ] No puedes quedarte sin ningún administrador activo.
- [ ] Más de 2 minutos en segundo plano: al volver pide el PIN.

## Cómo saber que el Módulo 3 está terminado

- [ ] **Inventario → menú → Categorías**: ya vienen Aguardiente, Ron, Cerveza, etc. Agregas una y renombras otra.
- [ ] Creas 3 productos, por ejemplo: Aguardiente 750 ml (1 por caja), Cerveza lata 330 ml (24 por caja) y Agua 600 ml.
- [ ] Al escribir precio y costo, el formulario muestra el margen.
- [ ] No deja crear dos productos con el mismo nombre y presentación.
- [ ] Inventario e Inicio avisan que hay productos **sin conteo inicial**.
- [ ] **Conteo de inventario**: en la cerveza puedes escribir cajas y unidades sueltas (3 cajas + 5 = 77). Guardas.
- [ ] El stock aparece en la lista; en la ficha del producto se ve el movimiento "Inventario inicial" con tu nombre.
- [ ] Haces otro conteo con una cantidad distinta: aparece un "Ajuste por conteo" con la diferencia.
- [ ] Un producto con stock igual o menor al mínimo aparece **por agotarse** en Inventario y en "Hay que comprar" en Inicio.
- [ ] Como empleado ves los productos y el stock, pero no precios, costos, ni los botones de crear, editar o contar.
- [ ] La Bitácora muestra los productos creados, los cambios de precio y los conteos.

## Permisos

| Acción | Administrador | Empleado |
|---|---|---|
| Ver Inicio, productos y stock | Sí | Sí |
| Ver precios, costos y valor del inventario | Sí | No |
| Crear y editar productos y categorías | Sí | No |
| Conteo de inventario | Sí | No |
| Ajustes, usuarios y bitácora | Sí | No |

## Cómo funciona el stock

El stock nunca se escribe a mano. Es la suma de los **movimientos** de cada producto:

- **Inventario inicial**: el primer conteo.
- **Ajuste por conteo**: la diferencia en conteos posteriores.
- **Compras** (módulo 4), **salidas sin venta** (módulo 5) y **vendido en la noche** (módulo 6).

Así siempre se sabe por qué cambió cada unidad y quién lo registró.

## Estructura

```
lib/
  main.dart, app.dart       Arranque, tema, idioma y bloqueo automático
  core/                     Base de datos, bitácora, navegación, tema, campos, utilidades
  features/
    acceso/                 Usuarios, PIN, sesión y permisos (Módulo 2)
    inventario/             Categorías, productos, movimientos y conteo (Módulo 3)
    ajustes/  bitacora/  inicio/  mas/
test/                       Pruebas de jornadas, pesos, PIN y cálculos de inventario
```

## Notas técnicas

- Base de datos en la versión 3. Al actualizar se agregan las tablas nuevas sin perder datos.
- Los valores en pesos se guardan como enteros, sin decimales.
- Si cambias tablas en `lib/core/database/tablas.dart`, vuelve a generar el código con `dart run build_runner build --delete-conflicting-outputs`.
