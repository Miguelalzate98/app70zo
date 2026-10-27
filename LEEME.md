# 70zo · App de inventario para la discoteca

Android y iPhone · Flutter · Funciona sin internet.

## Módulos terminados

| Módulo | Qué hace |
|---|---|
| 1 · Núcleo | Tema oscuro, navegación, base de datos local, bitácora y ajustes |
| 2 · Acceso | Usuarios administrador y empleado, ingreso con PIN, permisos y bloqueo automático |
| 3 · Productos e inventario inicial | Categorías, productos con precios, libro de movimientos, conteo de inventario y resumen en Inicio |
| 4 · Proveedores y compras | Proveedores, compras por caja o unidad, costo promedio, devoluciones y anulaciones |
| 5 · Salidas sin venta | Cortesías, roturas, consumo del personal y vencidos, con motivo y responsable |

## Instalar una actualización

Descomprime el zip y, en la terminal de Android Studio:

```
cd $HOME\Downloads\70zo-modulo-5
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

## Cómo saber que el Módulo 4 está terminado

- [ ] **Inventario → menú → Proveedores**: agregas un proveedor con teléfono.
- [ ] **Registrar compra** (carrito arriba en Inventario): eliges el proveedor y agregas productos.
- [ ] En la cerveza escribes cajas y el **costo de la caja**; la app calcula el costo por unidad y el subtotal.
- [ ] Antes de guardar, la línea muestra en cuánto queda el **costo promedio**.
- [ ] Al guardar, el stock sube y el costo del producto cambia al promedio. En la ficha aparece el movimiento "Compra"; tocándolo abre la compra.
- [ ] **Compras → menú → Registrar devolución**: devuelves unidades; el stock baja y no deja devolver más de lo que hay.
- [ ] **Anular** una compra pide el motivo, retira sus unidades y devuelve el costo anterior.
- [ ] No deja anular una compra cuyas unidades ya salieron (avisa que se corrija con un conteo).
- [ ] La Bitácora muestra cada compra, devolución y anulación con los cambios de costo.
- [ ] El empleado no ve Compras ni Proveedores.

## Cómo saber que el Módulo 5 está terminado

- [ ] En **Inventario**, el botón de salidas (caja con flecha, arriba) abre **Salidas sin venta**. Lo ven el administrador y el empleado.
- [ ] **Registrar salida**: eliges el tipo (cortesía, rotura, consumo del personal o vencido), para quién o responsable, motivo y productos.
- [ ] No deja guardar sin motivo ni sacar más unidades de las que hay.
- [ ] Al guardar, el stock baja. En la ficha del producto aparece el movimiento ("Cortesía", "Rotura"...), y al tocarlo abre la salida.
- [ ] La lista agrupa por noche con el total de unidades. El administrador además ve el costo de cada salida y de cada noche.
- [ ] El detalle muestra lo que costó y lo que se habría vendido (solo administrador).
- [ ] El administrador puede **anular** una salida con motivo: las unidades vuelven al inventario.
- [ ] **Inicio** muestra "Salidas esta noche" con las unidades (y el costo, para el administrador).
- [ ] La Bitácora muestra cada salida con productos, responsable y motivo.

## Permisos

| Acción | Administrador | Empleado |
|---|---|---|
| Ver Inicio, productos y stock | Sí | Sí |
| Ver precios, costos y valor del inventario | Sí | No |
| Crear y editar productos y categorías | Sí | No |
| Conteo de inventario | Sí | No |
| Compras, devoluciones y proveedores | Sí | No |
| Registrar salidas sin venta | Sí | Sí |
| Ver el valor de las salidas y anularlas | Sí | No |
| Ajustes, usuarios y bitácora | Sí | No |

## Cómo funciona el stock

El stock nunca se escribe a mano. Es la suma de los **movimientos** de cada producto:

- **Inventario inicial**: el primer conteo.
- **Ajuste por conteo**: la diferencia en conteos posteriores.
- **Compra** y **Devolución al proveedor** (módulo 4).
- **Cortesía**, **Rotura**, **Consumo del personal** y **Vencido o dañado** (módulo 5).
- **Vendido en la noche** (módulo 6).

Cada compra actualiza el **costo promedio ponderado**: si hay 10 botellas a $50.000 y llegan 10 a $60.000, el costo queda en $55.000. Con ese costo se calcula el valor del inventario y, más adelante, la ganancia de cada noche.

Así siempre se sabe por qué cambió cada unidad y quién lo registró.

## Estructura

```
lib/
  main.dart, app.dart       Arranque, tema, idioma y bloqueo automático
  core/                     Base de datos, bitácora, navegación, tema, campos, utilidades
  features/
    acceso/                 Usuarios, PIN, sesión y permisos (Módulo 2)
    inventario/             Categorías, productos, movimientos y conteo (Módulo 3)
    compras/                Proveedores, compras y devoluciones (Módulo 4)
    salidas/                Cortesías, roturas, consumo y vencidos (Módulo 5)
    ajustes/  bitacora/  inicio/  mas/
test/                       Pruebas de jornadas, pesos, PIN, inventario, costo promedio y salidas
```

## Notas técnicas

- Base de datos en la versión 5. Al actualizar se agregan las tablas nuevas sin perder datos.
- Los valores en pesos se guardan como enteros, sin decimales.
- Si cambias tablas en `lib/core/database/tablas.dart`, vuelve a generar el código con `dart run build_runner build --delete-conflicting-outputs`.
