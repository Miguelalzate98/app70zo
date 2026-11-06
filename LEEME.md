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
| 6 · Jornadas y cierre | Conteo al cerrar, cálculo de lo vendido, recaudo por método de pago, diferencia de caja, ganancia, corrección y compartir por WhatsApp o PDF |
| 7 · Inicio completo | Estado de la noche, accesos rápidos, última noche cerrada y últimas 7 noches con ventas y faltantes |
| 8 · Reportes | Ventas, ganancia, faltantes, recaudo, más vendidos, compras y pérdidas por semana, mes o fechas; exportar PDF y Excel |
| 9 · Pedido sugerido | Qué comprar y cuánto según el consumo semanal, agrupado por proveedor, enviado por WhatsApp o registrado como compra |
| 10 · Sincronización | Mismos datos en 2 o 3 celulares con Supabase, funcionando sin internet |
| 11 · Respaldo | Respaldo automático diario, copias para guardar en Drive o WhatsApp y restauración |

## Instalar una actualización

Descomprime el zip y, en la terminal de Android Studio:

```
cd $HOME\Downloads\70zo-modulo-11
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

## Cómo saber que el Módulo 6 está terminado

Prueba una noche completa:

- [ ] Antes de empezar: productos creados, conteo inicial hecho y alguna compra o salida registrada.
- [ ] Pestaña **Cierre → Cerrar la noche**: aparece la noche actual (y la anterior, si no se cerró).
- [ ] Cuentas todos los productos. El botón no se activa hasta contarlos todos y muestra cuántos faltan.
- [ ] Como empleado, el conteo es **a ciegas**: no se ve lo que dice la app. El administrador puede mostrarlo con un interruptor.
- [ ] Escribes el dinero recaudado por cada método de pago.
- [ ] **Revisar y cerrar** muestra el resumen: unidades vendidas, recaudado y, para el administrador, ventas, **diferencia** (faltante o sobrante) y ganancia.
- [ ] Al confirmar, el stock queda igual a lo contado y en la ficha de cada producto aparece "Vendido en la noche".
- [ ] Si cuentas más de lo que había, no lo toma como venta: aparece como "de más" y se ajusta el inventario.
- [ ] El detalle del cierre muestra el desglose por producto: inicial + entradas − salidas + ajustes − contado = vendido.
- [ ] **Compartir por WhatsApp** envía el resumen en texto y **Compartir PDF** envía el informe completo.
- [ ] **Corregir cierre** (administrador) lo anula con motivo y deja cerrar la noche de nuevo. Solo se puede corregir el último cierre.
- [ ] No deja cerrar dos veces la misma noche.
- [ ] Cambias el precio de un producto: los cierres anteriores no cambian.

## Cómo saber que el Módulo 7 está terminado

- [ ] **Inicio** muestra si la noche está **en curso** (punto verde) o **cerrada** (candado).
- [ ] Accesos rápidos: **Salida** y **Cerrar noche** para todos; **Compra** y **Conteo** solo para el administrador. "Cerrar noche" desaparece cuando la noche ya está cerrada.
- [ ] Tarjeta **Última noche**: unidades vendidas para todos; ventas, recaudado, ganancia y estado de la caja (cuadra, faltante o sobrante) solo para el administrador. Al tocarla abre el cierre.
- [ ] Con 2 o más noches cerradas, el administrador ve **Últimas noches**: barras de ventas por noche, punto rojo en las noches con faltante, total, promedio, ganancia y suma de faltantes. Tocar una barra abre ese cierre.
- [ ] Un cierre anulado no cuenta en estos resúmenes.

## Cómo saber que el Módulo 8 está terminado

- [ ] **Más → Reportes** (solo administrador). También desde "Ver reportes" en la tarjeta de últimas noches de Inicio.
- [ ] Periodos: **Esta semana** (lunes a domingo), **Semana pasada**, **Este mes**, **Mes pasado** y **Fechas** (eliges el rango en un calendario).
- [ ] Resumen: ventas, recaudado, diferencia neta, ganancia y margen, unidades y faltantes.
- [ ] Ventas por noche con el estado de la caja; al tocar una noche abre su cierre.
- [ ] Recaudo por método de pago con su porcentaje.
- [ ] Productos más vendidos (los 10 primeros o todos) y ventas por categoría con barras.
- [ ] Compras por proveedor, descontando devoluciones.
- [ ] Pérdidas por tipo de salida y faltantes o sobrantes encontrados en conteos de inventario.
- [ ] Los cierres, compras y salidas **anulados** no cuentan.
- [ ] **Exportar PDF** y **Exportar Excel** (botón de compartir arriba): el Excel trae hojas Resumen, Noches, Productos, Recaudo, Compras y Pérdidas.
- [ ] Deslizar hacia abajo actualiza el reporte.

## Cómo saber que el Módulo 9 está terminado

- [ ] **Inventario → menú → Pedido sugerido** (solo administrador). También desde "Pedido sugerido" junto a "Hay que comprar" en Inicio.
- [ ] Sin noches cerradas, explica que el pedido se basa en lo vendido.
- [ ] Con cierres, cada producto muestra stock, consumo por semana (ventas + salidas) y mínimo, y la cantidad sugerida en cajas o unidades.
- [ ] **Comprar para 1 o 2 semanas** y **según el consumo de las últimas 2, 4 u 8 semanas** cambian las cantidades.
- [ ] Los productos en caja se piden en **cajas completas**.
- [ ] Los productos se agrupan por el **proveedor de su última compra**; los nunca comprados van en "Sin proveedor registrado".
- [ ] Tocar un producto deja cambiar la cantidad; la casilla lo quita del pedido.
- [ ] **Enviar pedido** abre WhatsApp (u otra app) con la lista para el proveedor.
- [ ] **Registrar como compra** abre "Registrar compra" con el proveedor y los productos ya cargados al último costo; solo hay que confirmar cantidades y costos.

**Cómo se calcula:** consumo semanal = (vendido en los cierres + salidas sin venta) / semanas con datos. Se compra lo necesario para tener el consumo de las semanas elegidas más el stock mínimo, redondeado a cajas completas.

## Cómo saber que el Módulo 10 está terminado

Primero configura Supabase siguiendo **SINCRONIZACION.md** (una sola vez, unos 15 minutos).

- [ ] **Más → Sincronización** (solo administrador): vinculas el primer celular y dice cuántos registros subió.
- [ ] En Supabase, **Table Editor → productos** muestra tus productos.
- [ ] Vinculas el segundo celular: avisa que la nube ya tiene datos, confirmas, y aparecen los mismos usuarios, productos e inventario.
- [ ] Registras una compra en el celular 1; en menos de 2 minutos (o con **Sincronizar ahora**) el stock cambia en el celular 2.
- [ ] Registras una salida en el celular 2 en **modo avión**: "Más" muestra "1 cambios por subir". Quitas el modo avión y se sube sola.
- [ ] Una salida en cada celular sin internet: al reconectar, el stock descuenta las dos.
- [ ] Un empleado creado en un celular puede entrar con su PIN en el otro.
- [ ] **Desvincular** deja de sincronizar y conserva los datos.

## Cómo saber que el Módulo 11 está terminado

- [ ] **Más → Respaldo** (solo administrador).
- [ ] **Crear respaldo y guardarlo** abre el menú de compartir: guárdalo en Google Drive o envíatelo por WhatsApp.
- [ ] Al abrir la app aparece solo un respaldo **automático** por día; se guardan los últimos 7.
- [ ] **Restaurar desde un archivo**: eliges el archivo `.70zo` (por ejemplo, desde Drive) y la app muestra de qué fecha es y cuántos productos, movimientos, cierres y usuarios trae.
- [ ] Al confirmar, los datos del celular quedan iguales a los del respaldo y pide el PIN otra vez. Antes guarda una copia de lo que había.
- [ ] Un archivo que no es de 70zo muestra un aviso y no cambia nada.
- [ ] Si el celular está **sincronizado**, no deja restaurar hasta desvincularlo.

### Cómo recuperar todo si se pierde el celular

- **Con sincronización:** instala 70zo en otro celular y vincúlalo (SINCRONIZACION.md, paso 6). Los datos bajan de la nube.
- **Sin sincronización:** instala 70zo, crea un administrador temporal y en **Más → Respaldo → Restaurar desde un archivo** elige el último respaldo que guardaste en Drive o WhatsApp.
- **Si se borró el proyecto de Supabase:** restaura un respaldo en un celular desvinculado, crea un proyecto nuevo (SINCRONIZACION.md) y vincula ese celular primero; sube todo.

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
| Cerrar la noche (conteo y recaudo) | Sí | Sí, a ciegas |
| Ver ventas, diferencia y ganancia del cierre | Sí | No |
| Corregir cierres y compartirlos | Sí | No |
| Reportes y exportación | Sí | No |
| Pedido sugerido | Sí | No |
| Vincular y ver la sincronización | Sí | No |
| Respaldos y restauración | Sí | No |
| Ajustes, usuarios y bitácora | Sí | No |

## Cómo funciona el stock

El stock nunca se escribe a mano. Es la suma de los **movimientos** de cada producto:

- **Inventario inicial**: el primer conteo.
- **Ajuste por conteo**: la diferencia en conteos posteriores.
- **Compra** y **Devolución al proveedor** (módulo 4).
- **Cortesía**, **Rotura**, **Consumo del personal** y **Vencido o dañado** (módulo 5).
- **Vendido en la noche** (módulo 6), calculado al cerrar.

## Cómo funciona el cierre

Nadie registra ventas durante la noche. Al cerrar se cuenta lo que quedó y la app calcula:

**Vendido = inicial + entradas − salidas + ajustes − contado**

- **Ventas según el conteo** = lo vendido × precio de venta de cada producto.
- **Diferencia** = dinero recaudado − ventas según el conteo. Si es negativa hay **faltante**: pudo ser un robo, una cortesía sin registrar o un error al cobrar.
- **Ganancia bruta** = ventas − costo de lo vendido (costo promedio).

Cada cierre guarda los precios y costos del momento: si después cambian, los cierres pasados no se alteran.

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
    cierre/                 Cierre de la noche, cuadre y PDF (Módulo 6)
    inicio/                 Pantalla principal y resumen de noches (Módulo 7)
    reportes/               Reportes por periodo, PDF y Excel (Módulo 8)
    pedido/                 Pedido sugerido por proveedor (Módulo 9)
    sincronizacion/         Sincronización con Supabase (Módulo 10)
    respaldo/               Respaldos y restauración (Módulo 11)
supabase/esquema.sql        Tablas para crear en Supabase
    ajustes/  bitacora/  inicio/  mas/
test/                       Pruebas de jornadas, pesos, PIN, inventario, costo promedio, salidas, cierre, resumen de noches, reportes, pedido sugerido, sincronización y respaldos
```

## Notas técnicas

- Base de datos en la versión 7. Al actualizar se agregan las tablas nuevas sin perder datos.
- Los valores en pesos se guardan como enteros, sin decimales.
- Si cambias tablas en `lib/core/database/tablas.dart`, vuelve a generar el código con `dart run build_runner build --delete-conflicting-outputs`.
