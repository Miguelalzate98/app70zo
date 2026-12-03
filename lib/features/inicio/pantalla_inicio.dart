import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/router/esqueleto_app.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/widgets/logo.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../ajustes/metas.dart';
import '../avisos/servicio_avisos.dart';
import '../cierre/calculos_cierre.dart';
import '../cierre/cierre_providers.dart';
import '../cierre/cierres_repository.dart';
import '../compras/compras_providers.dart';
import '../compras/compras_repository.dart';
import '../compras/pantalla_deudas.dart';
import '../cuenta/cuenta_providers.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../pedido/pedido_providers.dart';
import '../pedido/tarjeta_pedido_inicio.dart';

Color get _verde => Colores70zo.verde;
Color get _rojo => Colores70zo.rojo;
Color get _naranja => Colores70zo.naranja;
Color get _morado => Colores70zo.morado;
Color get _azul => Colores70zo.azul;

/// Inicio: la noche, lo que necesita atención y cómo va la semana.
/// El inventario tiene su propia pestaña; aquí no se repite.
class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuracion = ref.watch(configuracionProvider);
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final esAdmin = ref.watch(esAdminProvider);
    final cierres = ref.watch(cierresProvider).value ?? const [];
    final dias = ref.watch(preferenciasAvisosProvider).value?.dias ??
        PreferenciasAvisos.porDefecto.dias;

    return Scaffold(
      body: configuracion.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudieron cargar los ajustes: $error')),
        data: (c) {
          final vigentes = [
            for (final r in cierres)
              if (!r.cierre.anulado) r,
          ];
          final cerradas = {for (final r in vigentes) r.cierre.jornada};
          final actual =
          fechaDeJornada(ahora, horaCorte: c.horaCorteJornada);
          // La noche que toca cerrar, o la actual si ya está cerrada. Una
          // noche de un día que no abre la discoteca no se pide cerrar.
          final porCerrar = nocheParaCerrar(
            ahora: ahora,
            actual: actual,
            cerradas: cerradas,
          );
          final noche = porCerrar != null && dias.contains(porCerrar.weekday)
              ? porCerrar
              : actual;
          CierreResumen? cierreNoche;
          for (final r in vigentes) {
            if (r.cierre.jornada == noche) cierreNoche = r;
          }

          final encabezado =
              _Encabezado(discoteca: c.nombreDiscoteca, ahora: ahora);
          final tarjetaNoche = _TarjetaNoche(
            noche: noche,
            actual: actual,
            cierre: cierreNoche,
            ahora: ahora,
            esAdmin: esAdmin,
          );
          final atencion = _Atencion(
            esAdmin: esAdmin,
            noche: noche,
            actual: actual,
            cerradas: cerradas,
            ahora: ahora,
          );
          final historial = esAdmin
              ? _Semana(jornadaActual: actual, cierres: vigentes)
              : _UltimaNoche(cierres: vigentes, excepto: cierreNoche);

          return RefreshIndicator(
            // Deslizar hacia abajo guarda ya en Google Drive.
            onRefresh: () => ref.read(nubeProvider.notifier).subir(),
            child: LayoutBuilder(
              builder: (context, limites) {
                // En el computador o la tableta: un tablero en dos
                // columnas (la noche y la semana a la izquierda; atajos,
                // pendientes y pedido a la derecha).
                final ancha = limites.maxWidth >= 760;
                final margen = ancha ? 32.0 : 16.0;
                final padding = EdgeInsets.fromLTRB(
                  margen,
                  MediaQuery.paddingOf(context).top + (ancha ? 28 : 12),
                  margen,
                  ancha ? 40 : 120,
                );

                if (!ancha) {
                  final secciones = <Widget>[
                    encabezado,
                    tarjetaNoche,
                    if (esAdmin) const _Atajos(),
                    atencion,
                    if (esAdmin) const TarjetaPedidoInicio(),
                    historial,
                  ];
                  return ListView(
                    padding: padding,
                    children: [
                      for (var i = 0; i < secciones.length; i++)
                        _Entrada(
                          indice: i,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: secciones[i],
                          ),
                        ),
                    ],
                  );
                }

                Widget columna(List<Widget> piezas, int desde) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < piezas.length; i++)
                          _Entrada(
                            indice: desde + i,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: piezas[i],
                            ),
                          ),
                      ],
                    );

                // Computador o tableta: el saludo con "Registrar" a la
                // derecha; la noche grande y la semana al lado; debajo, lo
                // pendiente y qué pedir.
                final hayPedido = esAdmin &&
                    (ref.watch(pedidoSugeridoProvider).value?.isNotEmpty ??
                        false);
                final sinCerrar = porCerrar != null ||
                    nochesAtrasadas(
                      actual: actual,
                      cerradas: cerradas,
                      dias: dias,
                    ).isNotEmpty;
                return ListView(
                  padding: padding,
                  children: [
                    _Entrada(
                      indice: 0,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 28),
                        child: Row(
                          children: [
                            Expanded(child: encabezado),
                            const SizedBox(width: 20),
                            FilledButton.icon(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                mostrarAccionesRapidas(
                                  context,
                                  esAdmin: esAdmin,
                                  nocheCerrada: !sinCerrar,
                                );
                              },
                              icon: const Icon(Icons.add_rounded),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Text('Registrar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: columna([tarjetaNoche], 1)),
                        const SizedBox(width: 24),
                        Expanded(child: columna([historial], 2)),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: columna([
                            atencion,
                            if (esAdmin) const _ResumenBodega(),
                          ], 3),
                        ),
                        if (hayPedido) ...[
                          const SizedBox(width: 24),
                          Expanded(
                            child: columna([const TarjetaPedidoInicio()], 4),
                          ),
                        ],
                      ],
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas generales
// ---------------------------------------------------------------------------

/// Cada sección aparece un poco después de la anterior, subiendo.
class _Entrada extends StatelessWidget {
  const _Entrada({required this.indice, required this.child});

  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + indice * 80),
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

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.accion, this.onAccion});

  final String texto;
  final String? accion;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (accion != null)
            TextButton(onPressed: onAccion, child: Text(accion!)),
        ],
      ),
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

// ---------------------------------------------------------------------------
// Encabezado
// ---------------------------------------------------------------------------

class _Encabezado extends ConsumerWidget {
  const _Encabezado({required this.discoteca, required this.ahora});

  final String discoteca;
  final DateTime ahora;

  String get _saludo {
    final hora = ahora.hour;
    if (hora >= 5 && hora < 12) return 'Buenos días';
    if (hora >= 12 && hora < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  /// El nombre de Ajustes sin la palabra "Discoteca" (ya va escrita
  /// aparte). Si está vacío, "70zo".
  String get _marca {
    var nombre = discoteca.trim();
    if (nombre.toLowerCase().startsWith('discoteca')) {
      nombre = nombre.substring('discoteca'.length).trim();
    }
    return nombre.isEmpty ? '70zo' : nombre;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final usuario = ref.watch(sesionProvider);
    final cuenta = ref.watch(cuentaProvider).value;
    final nube = ref.watch(nubeProvider);
    final nombre = (cuenta?.nombre ?? usuario?.nombre ?? '').trim();
    final primerNombre = nombre.split(' ').first;
    final inicial =
    nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase();
    final fecha = DateFormat("EEEE d 'de' MMMM", 'es').format(ahora);

    return Row(
      children: [
        const Logo70zo(tamano: 52),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                primerNombre.isEmpty ? _saludo : '$_saludo, $primerNombre',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colores70zo.textoSecundario,
                ),
              ),
              const SizedBox(height: 2),
              // "Discoteca" fino en blanco + el nombre grueso en dorado.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Discoteca ',
                      style: GoogleFonts.montserrat(
                        fontSize: 27,
                        fontWeight: FontWeight.w300,
                        color: Colores70zo.texto,
                        letterSpacing: -0.3,
                        height: 1.15,
                      ),
                    ),
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (zona) => LinearGradient(
                        colors: Colores70zo.claro
                            ? const [Color(0xFFD97706), Color(0xFFB45309)]
                            : const [
                                Colores70zo.acentoClaro,
                                Colores70zo.acento,
                              ],
                      ).createShader(zona),
                      child: Text(
                        _marca,
                        style: GoogleFonts.montserrat(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                fecha[0].toUpperCase() + fecha.substring(1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  color: Colores70zo.textoSecundario,
                ),
              ),
            ],
          ),
        ),
        // En el computador la cuenta ya está abajo en el menú lateral.
        if (context.tamanoPantalla != TamanoPantalla.amplia) ...[
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => context.go('/mas'),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: tema.colorScheme.primary,
                foregroundColor: tema.colorScheme.onPrimary,
                foregroundImage: cuenta?.foto == null
                    ? null
                    : NetworkImage(cuenta!.foto!),
                onForegroundImageError:
                cuenta?.foto == null ? null : (error, stack) {},
                child: Text(
                  inicial,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              if (cuenta != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      nube.subiendo
                          ? Icons.cloud_upload_rounded
                          : nube.error == null
                          ? Icons.cloud_done_rounded
                          : Icons.cloud_off_rounded,
                      size: 14,
                      color: nube.error == null ? _verde : _naranja,
                    ),
                  ),
                ),
            ],
          ),
        ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// La noche
// ---------------------------------------------------------------------------

/// Tarjeta grande con la noche: si está abierta o cerrada, y el botón
/// para cerrarla o ver lo que se vendió.
class _TarjetaNoche extends StatelessWidget {
  const _TarjetaNoche({
    required this.noche,
    required this.actual,
    required this.cierre,
    required this.ahora,
    required this.esAdmin,
  });

  final DateTime noche;

  /// La noche de hoy (puede ser otra si falta cerrar la anterior).
  final DateTime actual;
  final CierreResumen? cierre;
  final DateTime ahora;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final abierta = discotecaAbierta(ahora);
    final cerrada = cierre != null;
    // Falta cerrar una noche que ya terminó (por ejemplo, la de ayer): la
    // tarjeta habla de esa noche y no mezcla el estado de la de hoy.
    // También cuando la noche de hoy ya terminó (es de mañana y la
    // discoteca está cerrada) y nadie la ha cerrado.
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final pendiente = !cerrada &&
        (noche != actual || (!abierta && hoy.isAfter(noche)));
    // Verde: cerrada. Naranja: falta cerrarla. Morado: la noche en curso.
    final colores = cerrada
        ? const [Color(0xFF2E7D5B), Color(0xFF173D2E)]
        : pendiente
            ? const [Color(0xFFD9772B), Color(0xFF6B2E0C)]
            : const [Color(0xFF8E5CFF), Color(0xFF3F1F8C)];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colores,
        ),
        boxShadow: [
          BoxShadow(
            color: colores.first.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (pendiente)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'TERMINÓ · FALTA CERRARLA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                _Estado(abierta: abierta),
              const Spacer(),
              Text(
                noche != actual
                    ? 'Hoy: ${abierta ? 'abierta' : 'cerrada'}'
                    : textoProximoCambio(ahora),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            nombreJornada(noche),
            style: tema.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            cerrada
                ? 'Cerrada por ${cierre!.usuario ?? 'alguien'} · '
                '${formatoFechaHora(cierre!.cierre.fecha)}'
                : pendiente
                    ? 'Esta noche ya terminó. Anota lo que se vendió y el '
                        'inventario se actualiza solo.'
                    : 'Al terminar, anota lo que se vendió y el inventario '
                        'se actualiza solo.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          if (cerrada) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                if (esAdmin)
                  Expanded(
                    flex: 3,
                    child: _DatoBlanco(
                      titulo: 'Vendiste',
                      hijo: _Pesos(
                        cierre!.cierre.ventasEsperadas,
                        estilo: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                if (esAdmin) const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _DatoBlanco(
                    titulo: 'Unidades',
                    hijo: Text(
                      separarMiles(cierre!.cierre.unidadesVendidas),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                HapticFeedback.mediumImpact();
                context.go(
                  cerrada ? '/cierre/${cierre!.cierre.id}' : '/cierre/nuevo',
                );
              },
              icon: Icon(
                cerrada ? Icons.receipt_long_outlined : Icons.nightlife,
              ),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  cerrada ? 'Ver lo que se vendió' : 'Cerrar la noche',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoBlanco extends StatelessWidget {
  const _DatoBlanco({required this.titulo, required this.hijo});

  final String titulo;
  final Widget hijo;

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
          Text(
            titulo,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          hijo,
        ],
      ),
    );
  }
}

/// "ABIERTA" en verde (con un punto que late) o "CERRADA" en rojo.
class _Estado extends StatefulWidget {
  const _Estado({required this.abierta});

  final bool abierta;

  @override
  State<_Estado> createState() => _EstadoState();
}

class _EstadoState extends State<_Estado> with SingleTickerProviderStateMixin {
  late final AnimationController _latido = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _latido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.abierta ? _verde : _rojo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.35, end: 1).animate(_latido),
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            widget.abierta ? 'ABIERTA AHORA' : 'CERRADA AHORA',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Atajos (solo administrador)
// ---------------------------------------------------------------------------

class _Atajos extends StatelessWidget {
  const _Atajos();

  @override
  Widget build(BuildContext context) {
    final atajos = [
      (
      Icons.add_shopping_cart,
      'Registrar\ncompra',
      '/inventario/compras/nueva',
      _verde,
      ),
      (
      Icons.receipt_long_outlined,
      'Ver\ncompras',
      '/inventario/compras',
      _azul,
      ),
      (
      Icons.insights_rounded,
      'Ver\nreportes',
      '/mas/reportes',
      Colores70zo.acento,
      ),
    ];
    return Row(
      children: [
        for (var i = 0; i < atajos.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _Atajo(
              icono: atajos[i].$1,
              texto: atajos[i].$2,
              ruta: atajos[i].$3,
              color: atajos[i].$4,
            ),
          ),
        ],
      ],
    );
  }
}

class _Atajo extends StatefulWidget {
  const _Atajo({
    required this.icono,
    required this.texto,
    required this.ruta,
    required this.color,
  });

  final IconData icono;
  final String texto;
  final String ruta;
  final Color color;

  @override
  State<_Atajo> createState() => _AtajoState();
}

class _AtajoState extends State<_Atajo> {
  bool _abajo = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _abajo = true),
      onTapCancel: () => setState(() => _abajo = false),
      onTapUp: (_) => setState(() => _abajo = false),
      onTap: () {
        HapticFeedback.selectionClick();
        context.go(widget.ruta);
      },
      child: AnimatedScale(
        scale: _abajo ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 104,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.color.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(widget.icono, color: widget.color),
              const Spacer(),
              Text(
                widget.texto,
                maxLines: 2,
                style: tema.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Necesita atención
// ---------------------------------------------------------------------------

class _Aviso {
  const _Aviso(
    this.icono,
    this.color,
    this.titulo,
    this.detalle,
    this.ruta, {
    this.alTocar,
  });

  final IconData icono;
  final Color color;
  final String titulo;
  final String detalle;
  final String ruta;

  /// Si está, se hace esto al tocar en vez de abrir [ruta].
  final VoidCallback? alTocar;
}

/// Solo lo que hay que resolver: noches sin cerrar, deudas con
/// proveedores y cambios sin guardar en Drive. Si no hay nada, un
/// mensaje corto de "todo en orden".
class _Atencion extends ConsumerWidget {
  const _Atencion({
    required this.esAdmin,
    required this.noche,
    required this.actual,
    required this.cerradas,
    required this.ahora,
  });

  final bool esAdmin;
  final DateTime noche;
  final DateTime actual;
  final Set<DateTime> cerradas;
  final DateTime ahora;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final nube = ref.watch(nubeProvider);
    final compras = esAdmin
        ? (ref.watch(comprasProvider).value ?? const <CompraResumen>[])
        : const <CompraResumen>[];
    final porPagar = compras.where((r) => r.debe > 0).toList();
    final deuda = porPagar.fold<int>(0, (s, r) => s + r.debe);
    final viejas =
        porPagar.where((r) => diasSinPagar(r) >= diasDeudaVieja).toList();
    final deudaVieja = viejas.fold<int>(0, (s, r) => s + r.debe);

    // Noches anteriores que quedaron sin cerrar (todas, no solo la de
    // ayer). Solo de los días que abre la discoteca (Ajustes > Avisos), sin
    // repetir la que ya se muestra arriba y después del primer cierre (para
    // no avisar en una app nueva).
    final dias = ref.watch(preferenciasAvisosProvider).value?.dias ??
        PreferenciasAvisos.porDefecto.dias;
    final atrasadas = nochesAtrasadas(
      actual: actual,
      cerradas: cerradas,
      dias: dias,
    ).where((j) => j != noche).toList();

    final avisos = <_Aviso>[
      if (atrasadas.length == 1)
        _Aviso(
          Icons.nightlight_round,
          _morado,
          'Falta cerrar la ${nombreJornada(atrasadas.first).toLowerCase()}',
          'Ciérrala para que el inventario quede al día.',
          '/cierre/nuevo',
        ),
      if (atrasadas.length > 1)
        _Aviso(
          Icons.nightlight_round,
          _morado,
          'Faltan ${atrasadas.length} noches por cerrar',
          '${listaDeNoches(atrasadas)}. Ciérralas para que el inventario '
              'quede al día.',
          '/cierre/nuevo',
        ),
      if (viejas.isNotEmpty)
        _Aviso(
          Icons.warning_amber_rounded,
          _rojo,
          viejas.length == 1
              ? '1 factura lleva más de $diasDeudaVieja días sin pagar'
              : '${viejas.length} facturas llevan más de $diasDeudaVieja '
                  'días sin pagar',
          'Suman ${formatoPesos(deudaVieja)}. En total les debes '
              '${formatoPesos(deuda)} a proveedores.',
          '/inventario/compras/deudas',
        )
      else if (deuda > 0)
        _Aviso(
          Icons.schedule_rounded,
          _naranja,
          'Les debes ${formatoPesos(deuda)} a proveedores',
          '${porPagar.length} '
              '${porPagar.length == 1 ? 'factura' : 'facturas'} por pagar',
          '/inventario/compras/deudas',
        ),
      // Los datos siempre quedan en este equipo: el aviso es tranquilo.
      // En el computador ya se ve abajo en el menú lateral.
      if (nube.sinPermiso) ...[
        if (context.tamanoPantalla != TamanoPantalla.amplia)
        _Aviso(
          Icons.cloud_sync_rounded,
          _azul,
          'Toca para sincronizar con Google Drive',
          'Tus datos están guardados en este equipo. Google pide '
              'confirmar de nuevo para subir la copia.',
          '/mas',
          alTocar: () => ref.read(nubeProvider.notifier).subir(pedir: true),
        ),
      ]
      else if (nube.error != null)
        _Aviso(
          Icons.cloud_queue_rounded,
          _azul,
          'Copia en Drive pendiente',
          'Tus datos están guardados en este equipo. Se suben solos '
              'cuando vuelva el internet.',
          '/mas',
        ),
    ];

    if (avisos.isEmpty) {
      // "Todo al día" solo si de verdad no falta nada: ni cerrar la noche
      // que ya terminó ni sincronizar con el Drive.
      // (Mismo criterio de la tarjeta de la noche.)
      final hoy = DateTime(ahora.year, ahora.month, ahora.day);
      final nochePendiente = !cerradas.contains(noche) &&
          (noche != actual ||
              (!discotecaAbierta(ahora) && hoy.isAfter(noche)));
      if (nochePendiente || nube.sinPermiso) return const SizedBox.shrink();
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _verde.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: _verde),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Todo al día. No hay nada pendiente.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Titulo('Necesita tu atención'),
        for (final a in avisos)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: a.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (a.alTocar != null) {
                    a.alTocar!();
                  } else {
                    context.go(a.ruta);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: a.color.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(a.icono, color: a.color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.titulo,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              a.detalle,
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: a.color),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// La semana (solo administrador)
// ---------------------------------------------------------------------------

/// Lo vendido de lunes a domingo, comparado con la semana pasada.
class _Semana extends StatelessWidget {
  const _Semana({required this.jornadaActual, required this.cierres});

  final DateTime jornadaActual;
  final List<CierreResumen> cierres;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lunes = DateTime(
      jornadaActual.year,
      jornadaActual.month,
      jornadaActual.day - (jornadaActual.weekday - 1),
    );
    final lunesPasado = DateTime(lunes.year, lunes.month, lunes.day - 7);

    final porDia = <DateTime, Cierre>{
      for (final r in cierres) r.cierre.jornada: r.cierre,
    };
    final dias = [
      for (var i = 0; i < 7; i++)
        DateTime(lunes.year, lunes.month, lunes.day + i),
    ];
    final estaSemana = [
      for (final d in dias)
        if (porDia[d] != null) porDia[d]!,
    ];
    final venta = estaSemana.fold<int>(0, (s, c) => s + c.ventasEsperadas);
    final ganancia = estaSemana.fold<int>(
      0,
          (s, c) => s + c.ventasEsperadas - c.costoVendido,
    );
    var ventaPasada = 0;
    for (var i = 0; i < 7; i++) {
      final d = DateTime(
        lunesPasado.year,
        lunesPasado.month,
        lunesPasado.day + i,
      );
      ventaPasada += porDia[d]?.ventasEsperadas ?? 0;
    }
    final cambio =
    ventaPasada == 0 ? null : (venta - ventaPasada) / ventaPasada;
    final maximo = estaSemana.fold<int>(
      0,
          (m, c) => c.ventasEsperadas > m ? c.ventasEsperadas : m,
    );
    const letras = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(
          'Esta semana',
          accion: 'Reportes',
          onAccion: () => context.go('/mas/reportes'),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vendido',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        _Pesos(
                          venta,
                          estilo: tema.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cambio != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (cambio >= 0 ? _verde : _naranja)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cambio >= 0
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 16,
                            color: cambio >= 0 ? _verde : _naranja,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${cambio >= 0 ? '+' : ''}'
                                '${(cambio * 100).round()} %',
                            style: TextStyle(
                              color: cambio >= 0 ? _verde : _naranja,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              Text(
                estaSemana.isEmpty
                    ? 'Sin noches cerradas todavía.'
                    : 'Ganancia ${formatoPesos(ganancia)} · '
                    '${estaSemana.length} '
                    '${estaSemana.length == 1 ? 'noche' : 'noches'}'
                    '${cambio != null ? ' · vs. semana pasada' : ''}',
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              // Sin noches cerradas, en vez de barras vacías se explica
              // qué va a aparecer aquí.
              if (estaSemana.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cierra tu primera noche de la semana para ver aquí '
                          'cuánto vendiste cada día.',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: _BarraDia(
                          letra: letras[i],
                          cierre: porDia[dias[i]],
                          maximo: maximo,
                          hoy: dias[i] == jornadaActual,
                          retraso: i,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Metas(jornadaActual: jornadaActual, cierres: cierres),
      ],
    );
  }
}

/// Cuánto se lleva de la meta del mes y cómo le fue a la última noche
/// frente a su meta. Sin metas, un enlace discreto para ponerlas.
class _Metas extends ConsumerWidget {
  const _Metas({required this.jornadaActual, required this.cierres});

  final DateTime jornadaActual;
  final List<CierreResumen> cierres;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final metas = ref.watch(metasProvider).value;
    if (metas == null) return const SizedBox.shrink();

    if (metas.noche <= 0 && metas.mes <= 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go('/mas/ajustes'),
            icon: const Icon(Icons.flag_outlined, size: 18),
            label: const Text('Ponle una meta de venta a la noche y al mes'),
          ),
        ),
      );
    }

    final delMes = [
      for (final r in cierres)
        if (r.cierre.jornada.year == jornadaActual.year &&
            r.cierre.jornada.month == jornadaActual.month)
          r.cierre,
    ];
    final vendidoMes = delMes.fold<int>(0, (s, c) => s + c.ventasEsperadas);
    Cierre? ultima;
    for (final r in cierres) {
      final c = r.cierre;
      if (c.jornada.isAfter(jornadaActual)) continue;
      if (ultima == null || c.jornada.isAfter(ultima.jornada)) ultima = c;
    }
    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
      'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.flag_rounded, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Metas de venta',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Cambiar metas',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.go('/mas/ajustes'),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            if (metas.mes > 0) ...[
              const SizedBox(height: 8),
              _BarraMeta(
                titulo: 'Mes de ${meses[jornadaActual.month - 1]}',
                vendido: vendidoMes,
                meta: metas.mes,
              ),
            ],
            if (metas.noche > 0) ...[
              const SizedBox(height: 14),
              if (ultima == null)
                Text(
                  'Meta por noche: ${formatoPesos(metas.noche)}. Aparece '
                  'aquí cuando cierres la primera noche.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                _BarraMeta(
                  titulo: ultima.jornada == jornadaActual
                      ? 'Esta noche'
                      : 'Última noche '
                          '(${DateFormat('EEE d', 'es').format(ultima.jornada)})',
                  vendido: ultima.ventasEsperadas,
                  meta: metas.noche,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarraMeta extends StatelessWidget {
  const _BarraMeta({
    required this.titulo,
    required this.vendido,
    required this.meta,
  });

  final String titulo;
  final int vendido;
  final int meta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final avance = avanceMeta(vendido, meta);
    final cumplida = avance >= 1;
    final color = cumplida ? _verde : tema.colorScheme.primary;
    final falta = meta - vendido;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: tema.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${(avance * 100).round()} %',
              style: TextStyle(color: color, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: avance.clamp(0.0, 1.0),
            minHeight: 10,
            color: color,
            backgroundColor: tema.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          cumplida
              ? '¡Meta cumplida! ${formatoPesos(vendido)} de '
                  '${formatoPesos(meta)}'
              : '${formatoPesos(vendido)} de ${formatoPesos(meta)} · '
                  'faltan ${formatoPesos(falta)}',
          style: tema.textTheme.bodySmall
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _BarraDia extends StatelessWidget {
  const _BarraDia({
    required this.letra,
    required this.cierre,
    required this.maximo,
    required this.hoy,
    required this.retraso,
  });

  final String letra;
  final Cierre? cierre;
  final int maximo;
  final bool hoy;
  final int retraso;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final valor = cierre?.ventasEsperadas ?? 0;
    final fraccion = maximo == 0 ? 0.0 : valor / maximo;
    const alto = 84.0;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: cierre == null ? null : () => context.go('/cierre/${cierre!.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: alto,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraccion),
                  duration: Duration(milliseconds: 600 + retraso * 70),
                  curve: Curves.easeOutCubic,
                  builder: (context, f, _) => Container(
                    height: cierre == null ? 6 : (alto * f).clamp(8.0, alto),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: cierre == null
                          ? tema.colorScheme.surfaceContainerHighest
                          : null,
                      gradient: cierre == null
                          ? null
                          : LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          _morado.withValues(alpha: 0.55),
                          _morado,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hoy ? tema.colorScheme.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                letra,
                style: tema.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: hoy
                      ? tema.colorScheme.onPrimary
                      : tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Última noche (empleado)
// ---------------------------------------------------------------------------

/// Para el empleado: unidades de la última noche cerrada (sin dinero).
class _UltimaNoche extends StatelessWidget {
  const _UltimaNoche({required this.cierres, required this.excepto});

  final List<CierreResumen> cierres;
  final CierreResumen? excepto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final otras = cierres.where((r) => r != excepto).toList()
      ..sort((a, b) => b.cierre.jornada.compareTo(a.cierre.jornada));
    if (otras.isEmpty) return const SizedBox.shrink();
    final ultima = otras.first.cierre;

    return Material(
      color: tema.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.go('/cierre/${ultima.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: _morado),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Última noche cerrada',
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${formatoFechaCorta(ultima.jornada)} · '
                          '${ultima.unidadesVendidas} unidades vendidas',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Computador: cuánta plata hay en la bodega y qué se está acabando, para
/// no tener que entrar a Productos a mirarlo.
class _ResumenBodega extends ConsumerWidget {
  const _ResumenBodega();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final lista = ref.watch(productosConStockProvider).value;
    if (lista == null) return const SizedBox.shrink();
    final activos = lista.where((i) => i.producto.activo).toList();
    if (activos.isEmpty) return const SizedBox.shrink();
    final costo = activos.fold<int>(0, (s, i) => s + i.valorCosto);
    final venta = activos.fold<int>(0, (s, i) => s + i.valorVenta);
    final porAcabarse = activos
        .where(
          (i) => !i.sinConteoInicial && i.estado != EstadoStock.normal,
        )
        .length;

    Widget cifra(String titulo, String valor, Color color) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valor,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(
          'Tu bodega',
          accion: 'Ver productos',
          onAccion: () => context.go('/inventario'),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              cifra('Plata en bodega', formatoPesos(costo), tema.colorScheme.onSurface),
              const SizedBox(width: 12),
              cifra('Si vendes todo', formatoPesos(venta), _verde),
              const SizedBox(width: 12),
              cifra(
                'Por agotarse',
                porAcabarse == 1 ? '1 producto' : '$porAcabarse productos',
                porAcabarse == 0 ? tema.colorScheme.onSurface : _naranja,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
