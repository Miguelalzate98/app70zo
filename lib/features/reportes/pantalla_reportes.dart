import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/widgets/estado_vacio.dart';
import '../ajustes/ajustes_providers.dart';
import '../inventario/calculos.dart';
import 'exportar_reporte.dart';
import 'reporte.dart';
import 'reportes_providers.dart';

Color get _verde => Colores70zo.verde;
Color get _naranja => Colores70zo.naranja;
Color get _azul => Colores70zo.azul;
Color get _morado => Colores70zo.morado;
const _oro = Color(0xFFFFC233);
const _plata = Color(0xFFC0C7D1);
const _bronce = Color(0xFFD08A4E);

List<Color> get _coloresCategoria => [
  Colores70zo.morado,
  Colores70zo.azul,
  Colores70zo.acento,
  Colores70zo.verde,
  Colores70zo.naranja,
  Color(0xFFF06292),
  Color(0xFFFFD54F),
  Color(0xFF80CBC4),
];

/// Reportes por periodo: lo que se vendió, lo que se compró y lo que se
/// perdió en los conteos.
/// Solo administrador.
class PantallaReportes extends ConsumerStatefulWidget {
  const PantallaReportes({super.key});

  @override
  ConsumerState<PantallaReportes> createState() => _PantallaReportesState();
}

class _PantallaReportesState extends ConsumerState<PantallaReportes> {
  TipoPeriodo _tipo = TipoPeriodo.estaSemana;
  Periodo? _personalizado;
  bool _todosLosProductos = false;

  Periodo _periodo(DateTime jornadaActual) {
    if (_tipo == TipoPeriodo.personalizado && _personalizado != null) {
      return _personalizado!;
    }
    return calcularPeriodo(_tipo, jornadaActual);
  }

  Future<void> _elegirFechas(DateTime jornadaActual) async {
    final inicial = _personalizado ?? calcularPeriodo(_tipo, jornadaActual);
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(jornadaActual.year + 1, 12, 31),
      initialDateRange: DateTimeRange(start: inicial.desde, end: inicial.hasta),
      helpText: 'Noches del reporte',
    );
    if (rango == null) return;
    setState(() {
      _tipo = TipoPeriodo.personalizado;
      _personalizado = (
      desde: DateTime(rango.start.year, rango.start.month, rango.start.day),
      hasta: DateTime(rango.end.year, rango.end.month, rango.end.day),
      );
    });
  }

  /// [elegido]: 'pdf' o 'excel'. Si es null, se pregunta.
  Future<void> _exportar(Reporte reporte, [String? elegido]) async {
    final formato = elegido ?? await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('PDF'),
              subtitle: const Text('Para imprimir o enviar por WhatsApp'),
              onTap: () => Navigator.of(contexto).pop('pdf'),
            ),
            ListTile(
              leading: const Icon(Icons.table_chart_outlined),
              title: const Text('Excel'),
              subtitle: const Text('Para sacar cuentas en el computador'),
              onTap: () => Navigator.of(contexto).pop('excel'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (formato == null || !mounted) return;
    final discoteca =
        ref.read(configuracionProvider).value?.nombreDiscoteca ?? '70zo';
    final mensajero = ScaffoldMessenger.of(context);
    try {
      if (formato == 'pdf') {
        await compartirPdfReporte(reporte, discoteca: discoteca);
      } else {
        await compartirExcel(reporte, discoteca: discoteca);
      }
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo exportar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final jornadaActual = fechaDeJornada(
      ahora,
      horaCorte: configuracion?.horaCorteJornada ?? 16,
    );
    final periodo = _periodo(jornadaActual);
    final reporte = ref.watch(reporteProvider(periodo));

    return Scaffold(
      appBar: AppBar(
        // En el computador "Reportes" está en el menú lateral: sin flecha.
        automaticallyImplyLeading:
            context.tamanoPantalla != TamanoPantalla.amplia,
        title: const Text('Reportes'),
        actions: [
          if (reporte.value != null && !reporte.value!.vacio)
            IconButton(
              tooltip: 'Compartir',
              icon: const Icon(Icons.ios_share),
              onPressed: () => _exportar(reporte.value!),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reporteProvider(periodo).future),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            const _EntradaQuietos(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  for (final tipo in TipoPeriodo.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tipo.etiqueta),
                        avatar: tipo == TipoPeriodo.personalizado
                            ? const Icon(Icons.date_range, size: 18)
                            : null,
                        selected: _tipo == tipo,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          if (tipo == TipoPeriodo.personalizado) {
                            _elegirFechas(jornadaActual);
                          } else {
                            setState(() => _tipo = tipo);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Text(
                'Noches del ${textoPeriodo(periodo)}',
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ),
            if (reporte.value != null && !reporte.value!.vacio)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _exportar(reporte.value!, 'pdf'),
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Descargar PDF'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _exportar(reporte.value!, 'excel'),
                        icon: const Icon(Icons.table_chart_outlined),
                        label: const Text('Descargar Excel'),
                      ),
                    ),
                  ],
                ),
              ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: reporte.when(
                loading: () => const Padding(
                  key: ValueKey('cargando'),
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  key: const ValueKey('error'),
                  padding: const EdgeInsets.all(32),
                  child: Text('No se pudo generar el reporte: $error'),
                ),
                data: (r) => r.vacio
                    ? const _Vacio(key: ValueKey('vacio'))
                    : _Contenido(
                  key: ValueKey(periodo),
                  reporte: r,
                  todosLosProductos: _todosLosProductos,
                  onVerTodos: () => setState(
                        () => _todosLosProductos = !_todosLosProductos,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Acceso a "Casi no se venden" (no depende de las fechas de arriba).
class _EntradaQuietos extends StatelessWidget {
  const _EntradaQuietos();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: _naranja.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radios70zo.pequeno),
          onTap: () {
            HapticFeedback.selectionClick();
            context.go('/mas/reportes/quietos');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.hourglass_bottom_rounded, color: _naranja),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Productos que casi no se venden',
                        style: tema.textTheme.titleSmall,
                      ),
                      Text(
                        'Lo que tienes en bodega y no rota',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: _naranja),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({super.key});

  @override
  Widget build(BuildContext context) {
    return EstadoVacio(
      icono: Icons.insights_outlined,
      titulo: 'No hay datos en estas fechas',
      texto: 'Los reportes se arman solos con las noches que cierres y las '
          'compras que registres. Prueba con otras fechas o empieza hoy.',
      pasos: const [
        'Al terminar cada noche, ciérrala en "Ventas de la noche".',
        'Registra en "Compras" lo que llega de los proveedores.',
        'Vuelve aquí: verás lo que más sale y lo que se compró.',
      ],
      accion: 'Ir a Ventas de la noche',
      iconoAccion: Icons.nightlife,
      onAccion: () => context.go('/cierre'),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    super.key,
    required this.reporte,
    required this.todosLosProductos,
    required this.onVerTodos,
  });

  final Reporte reporte;
  final bool todosLosProductos;
  final VoidCallback onVerTodos;

  @override
  Widget build(BuildContext context) {
    final r = reporte.resumen;
    final productos = todosLosProductos
        ? reporte.productos
        : reporte.productos.take(10).toList();
    final diferencias = reporte.diferencias;

    Widget grupo(List<Widget> piezas) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: piezas,
        );

    // Cada parte del reporte es un grupo: en el celular van uno debajo del
    // otro (como siempre) y en pantallas grandes, en dos columnas.
    final grupos = <Widget>[
      grupo([
        const SizedBox(height: 12),
        _Aparecer(
          orden: 0,
          child: _TarjetaVentas(reporte: reporte),
        ),
        const SizedBox(height: 12),
        _Aparecer(
          orden: 1,
          child: Row(
            children: [
              Expanded(
                child: _Mini(
                  titulo: 'Compraste',
                  valor: reporte.totalCompras,
                  icono: Icons.local_shipping_outlined,
                  color: _azul,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Mini(
                  titulo: 'Debes de esas compras',
                  valor: reporte.deudaCompras,
                  icono: Icons.schedule_rounded,
                  color: reporte.deudaCompras > 0 ? _naranja : _verde,
                  onTap: reporte.deudaCompras > 0
                      ? () => context.go('/inventario/compras')
                      : null,
                ),
              ),
            ],
          ),
        ),
        if (r.ventas > 0 || reporte.totalCompras > 0) ...[
          const SizedBox(height: 12),
          _Aparecer(
            orden: 2,
            child: _VentasVsCompras(
              ventas: r.ventas,
              compras: reporte.totalCompras,
            ),
          ),
        ],
      ]),
      if (reporte.noches.isNotEmpty)
        grupo([
          const _Titulo('Venta de cada noche', Icons.bar_chart_rounded),
          _Aparecer(orden: 3, child: _GraficaNoches(reporte: reporte)),
        ]),
      if (reporte.productos.isNotEmpty)
        grupo([
          const _Titulo('Lo que más se vendió', Icons.emoji_events_outlined),
          _Aparecer(
            orden: 4,
            child: _Podio(productos: reporte.productos.take(3).toList()),
          ),
          const SizedBox(height: 8),
          for (var i = 3; i < productos.length; i++)
            _FilaProducto(puesto: i + 1, producto: productos[i]),
          if (reporte.productos.length > 10)
            TextButton(
              onPressed: onVerTodos,
              child: Text(
                todosLosProductos
                    ? 'Ver solo los 10 primeros'
                    : 'Ver los ${reporte.productos.length} productos',
              ),
            ),
        ]),
      if (reporte.productos.isNotEmpty)
        grupo([
          const _Titulo('Ventas por categoría', Icons.donut_large_rounded),
          _Categorias(categorias: reporte.categorias, total: r.ventas),
        ]),
      if (reporte.proveedores.isNotEmpty)
        grupo([
          const _Titulo('Compras por proveedor', Icons.storefront_outlined),
          for (final p in reporte.proveedores) _FilaProveedor(proveedor: p),
        ]),
      if (diferencias.unidadesFaltantes > 0 ||
          diferencias.unidadesSobrantes > 0)
        grupo([
          const _Titulo('Diferencias en los conteos', Icons.fact_check_outlined),
          if (diferencias.unidadesFaltantes > 0)
            _FilaSimple(
              'Faltaron ${separarMiles(diferencias.unidadesFaltantes)} '
                  '${diferencias.unidadesFaltantes == 1 ? 'unidad' : 'unidades'}',
              formatoPesos(diferencias.valorFaltante),
            ),
          if (diferencias.unidadesSobrantes > 0)
            _FilaSimple(
              'Sobraron ${separarMiles(diferencias.unidadesSobrantes)} '
                  '${diferencias.unidadesSobrantes == 1 ? 'unidad' : 'unidades'}',
              formatoPesos(diferencias.valorSobrante),
            ),
        ]),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: RejillaAdaptable(
        anchoMinimo: 380,
        maxColumnas: 2,
        espacio: 24,
        espacioVertical: 0,
        children: grupos,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

/// Aparece deslizándose desde abajo, una tarjeta después de otra.
class _Aparecer extends StatelessWidget {
  const _Aparecer({required this.orden, required this.child});

  final int orden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + orden * 90),
      curve: Curves.easeOutCubic,
      builder: (context, valor, hijo) => Opacity(
        opacity: valor,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - valor)),
          child: hijo,
        ),
      ),
      child: child,
    );
  }
}

/// Número en pesos que sube desde 0.
class _Pesos extends StatelessWidget {
  const _Pesos(this.valor, {this.estilo});

  final int valor;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valor.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(formatoPesos(v.round()), style: estilo),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.icono);

  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 4, 10),
      child: Row(
        children: [
          Icon(icono, size: 20, color: tema.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            texto,
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta principal: cuánto se vendió y cuánto se ganó.
class _TarjetaVentas extends StatelessWidget {
  const _TarjetaVentas({required this.reporte});

  final Reporte reporte;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = reporte.resumen;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Colores70zo.nocheAbierta,
        ),
        boxShadow: [
          BoxShadow(
            color: _morado.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.nightlife, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Vendiste',
                style: tema.textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _Pesos(
            r.ventas,
            estilo: tema.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            r.noches == 0
                ? 'Sin noches cerradas en estas fechas'
                : '${separarMiles(r.unidades)} unidades en ${r.noches} '
                '${r.noches == 1 ? 'noche' : 'noches'}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          if (r.noches > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _DatoBlanco(
                    titulo: 'Unidades por noche',
                    valor: separarMiles((r.unidades / r.noches).round()),
                    icono: Icons.local_bar_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DatoBlanco(
                    titulo: 'Venta por noche',
                    valor: formatoPesos(r.promedioVentas),
                    icono: Icons.calendar_today_rounded,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DatoBlanco extends StatelessWidget {
  const _DatoBlanco({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  final String titulo;
  final String valor;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.onTap,
  });

  final String titulo;
  final int valor;
  final IconData icono;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icono, size: 18, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      titulo,
                      maxLines: 2,
                      style: tema.textTheme.labelMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.chevron_right, size: 18, color: color),
                ],
              ),
              const SizedBox(height: 6),
              _Pesos(
                valor,
                estilo: tema.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dos barras: lo vendido y lo comprado en el periodo.
class _VentasVsCompras extends StatelessWidget {
  const _VentasVsCompras({required this.ventas, required this.compras});

  final int ventas;
  final int compras;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final maximo = ventas > compras ? ventas : compras;
    final diferencia = ventas - compras;

    Widget barra(String etiqueta, int valor, Color color) {
      final fraccion = maximo == 0 ? 0.0 : valor / maximo;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              child: Text(etiqueta, style: tema.textTheme.labelLarge),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, medidas) => Stack(
                  children: [
                    Container(
                      height: 26,
                      decoration: BoxDecoration(
                        color: tema.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraccion),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      builder: (context, f, _) => Container(
                        height: 26,
                        width: medidas.maxWidth * f,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Text(
                            formatoPesos(valor),
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ventas vs. compras',
            style: tema.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          barra('Vendiste', ventas, _verde),
          barra('Compraste', compras, _azul),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                diferencia >= 0
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 18,
                color: diferencia >= 0 ? _verde : _naranja,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  diferencia >= 0
                      ? 'Vendiste ${formatoPesos(diferencia)} más de lo que '
                      'compraste.'
                      : 'Compraste ${formatoPesos(-diferencia)} más de lo que '
                      'vendiste (mercancía que queda en inventario).',
                  style: tema.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barras con la venta de cada noche. Tocar una abre su cierre.
class _GraficaNoches extends StatelessWidget {
  const _GraficaNoches({required this.reporte});

  final Reporte reporte;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final noches = reporte.noches;
    final maximo = noches.fold<int>(
      0,
          (m, c) => c.ventasEsperadas > m ? c.ventasEsperadas : m,
    );
    final mejor = noches.isEmpty
        ? null
        : noches.reduce((a, b) => b.ventasEsperadas > a.ventasEsperadas ? b : a);
    const alto = 150.0;
    final dia = DateFormat('EEE', 'es');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mejor != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: _oro, size: 18),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Mejor noche: ${formatoFechaCorta(mejor.jornada)} · '
                          '${formatoPesos(mejor.ventasEsperadas)}',
                      style: tema.textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < noches.length; i++)
                  _Barra(
                    alto: alto,
                    fraccion: maximo == 0
                        ? 0
                        : noches[i].ventasEsperadas / maximo,
                    valor: noches[i].ventasEsperadas,
                    etiqueta: '${dia.format(noches[i].jornada)}\n'
                        '${noches[i].jornada.day}',
                    destacada: identical(noches[i], mejor),
                    retraso: i,
                    onTap: () => context.go('/cierre/${noches[i].id}'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({
    required this.alto,
    required this.fraccion,
    required this.valor,
    required this.etiqueta,
    required this.destacada,
    required this.retraso,
    required this.onTap,
  });

  final double alto;
  final double fraccion;
  final int valor;
  final String etiqueta;
  final bool destacada;
  final int retraso;
  final VoidCallback onTap;

  String _corto(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)} M';
    if (v >= 1000) return '${(v / 1000).round()} mil';
    return '$v';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = destacada ? _oro : _morado;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 52,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _corto(valor),
              style: tema.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: destacada ? _oro : null,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: alto,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraccion),
                  duration: Duration(milliseconds: 600 + retraso * 60),
                  curve: Curves.easeOutBack,
                  builder: (context, f, _) => Container(
                    width: 28,
                    height: (alto * f).clamp(4.0, alto),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [color.withValues(alpha: 0.55), color],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              etiqueta,
              textAlign: TextAlign.center,
              style: tema.textTheme.labelSmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Los tres productos más vendidos, con medalla.
class _Podio extends StatelessWidget {
  const _Podio({required this.productos});

  final List<VentaProducto> productos;

  @override
  Widget build(BuildContext context) {
    const medallas = [_oro, _plata, _bronce];
    return Column(
      children: [
        for (var i = 0; i < productos.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
              color: medallas[i].withValues(alpha: 0.12),
              border: Border.all(color: medallas[i].withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: medallas[i],
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productos[i].nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${productos[i].unidades} vendidas · '
                            '${productos[i].categoria}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatoPesos(productos[i].ventas),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: medallas[i],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({required this.puesto, required this.producto});

  final int puesto;
  final VentaProducto producto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$puesto',
              textAlign: TextAlign.center,
              style: tema.textTheme.labelLarge
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${producto.unidades} und · ${producto.categoria}',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatoPesos(producto.ventas),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Barra apilada con el peso de cada categoría y la lista debajo.
class _Categorias extends StatelessWidget {
  const _Categorias({required this.categorias, required this.total});

  final List<VentaCategoria> categorias;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final suma = categorias.fold<int>(0, (s, c) => s + c.ventas);
    final base = suma == 0 ? 1 : suma;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 18,
              child: Row(
                children: [
                  for (var i = 0; i < categorias.length; i++)
                    if (categorias[i].ventas > 0)
                      Expanded(
                        flex: _peso(categorias[i].ventas, base),
                        child: Container(
                          color: _coloresCategoria[
                          i % _coloresCategoria.length],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < categorias.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _coloresCategoria[i % _coloresCategoria.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(categorias[i].nombre)),
                  Text(
                    '${categorias[i].unidades} und · ',
                    style: tema.textTheme.bodySmall,
                  ),
                  Text(
                    formatoPesos(categorias[i].ventas),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      formatoPorcentaje(categorias[i].ventas / base),
                      textAlign: TextAlign.end,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

int _peso(int valor, int base) {
  final peso = valor * 1000 ~/ base;
  return peso < 1 ? 1 : peso;
}

class _FilaProveedor extends StatelessWidget {
  const _FilaProveedor({required this.proveedor});

  final CompraProveedor proveedor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = proveedor;
    final inicial = p.nombre.trim().isEmpty ? '?' : p.nombre.trim()[0];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _azul.withValues(alpha: 0.2),
            foregroundColor: _azul,
            child: Text(
              inicial.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  [
                    '${p.cantidad} ${p.cantidad == 1 ? 'factura' : 'facturas'}',
                    if (p.devoluciones > 0)
                      'devoluciones ${formatoPesos(p.devoluciones)}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (p.debe > 0 ? _naranja : _verde)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    p.debe > 0 ? 'Debes ${formatoPesos(p.debe)}' : 'Pagado',
                    style: TextStyle(
                      color: p.debe > 0 ? _naranja : _verde,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatoPesos(p.neto),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _FilaSimple extends StatelessWidget {
  const _FilaSimple(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
