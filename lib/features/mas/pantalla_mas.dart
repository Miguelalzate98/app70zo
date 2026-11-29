import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/logo.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../avisos/servicio_avisos.dart';
import '../compras/compras_providers.dart';
import '../cuenta/bloqueo.dart';
import '../cuenta/cuenta_providers.dart';
import '../cuenta/servicio_drive.dart';
import '../respaldo/respaldo_providers.dart';

/// Pestaña "Más": tu cuenta de Google, cómo están tus datos y lo que se
/// administra (reportes, ajustes y proveedores).
class PantallaMas extends ConsumerWidget {
  const PantallaMas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bloques = <Widget>[
      const _TarjetaPerfil(),
      const _TarjetaReportes(),
      const _EstadoDatos(),
      const _Titulo('Administrar'),
      const _FilaAdministrar(),
      const _Titulo('Seguridad'),
      // En el navegador no hay huella ni rostro.
      if (!kIsWeb) const TarjetaBiometria(),
      const _BotonSalir(),
      const _Version(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: LayoutBuilder(
        builder: (context, limites) {
          // Celular: todo en una columna, como siempre.
          if (limites.maxWidth < 760) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                for (var i = 0; i < bloques.length; i++)
                  _Entrada(indice: i, child: bloques[i]),
              ],
            );
          }

          // Computador: la cuenta y los datos a la izquierda; reportes y lo
          // que se administra a la derecha.
          Widget columna(List<Widget> piezas, int desde) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < piezas.length; i++)
                    _Entrada(indice: desde + i, child: piezas[i]),
                ],
              );

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: columna([
                      const _TarjetaPerfil(),
                      const _EstadoDatos(),
                    ], 0),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: columna([
                      const _TarjetaReportes(),
                      const _Titulo('Administrar'),
                      const _FilaAdministrar(),
                      const _Titulo('Sesión'),
                      if (!kIsWeb) const TarjetaBiometria(),
                      const _BotonSalir(),
                    ], 1),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const _Entrada(indice: 6, child: _Version()),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Utilidades
// ---------------------------------------------------------------------------

/// "ahora mismo", "hace 5 min", "hace 3 h", "ayer", "hace 4 días".
String _hace(DateTime fecha, DateTime ahora) {
  final d = ahora.difference(fecha);
  if (d.inMinutes < 1) return 'ahora mismo';
  if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
  if (d.inHours < 24) return 'hace ${d.inHours} h';
  if (d.inDays == 1) return 'ayer';
  if (d.inDays < 30) return 'hace ${d.inDays} días';
  return formatoFechaCorta(fecha);
}

String _saludo(DateTime ahora) {
  final h = ahora.hour;
  if (h >= 5 && h < 12) return 'Buenos días';
  if (h >= 12 && h < 18) return 'Buenas tardes';
  return 'Buenas noches';
}

void _abrir(BuildContext context, String ruta) {
  HapticFeedback.selectionClick();
  context.go(ruta);
}

/// Aparece con un pequeño deslizamiento, uno detrás de otro.
class _Entrada extends StatelessWidget {
  const _Entrada({required this.indice, required this.child});

  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + indice * 70),
      curve: Curves.easeOutCubic,
      builder: (context, v, hijo) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - v)),
          child: hijo,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: child,
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        texto.toUpperCase(),
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Perfil (cuenta de Google)
// ---------------------------------------------------------------------------

class _TarjetaPerfil extends ConsumerWidget {
  const _TarjetaPerfil();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final cuenta = ref.watch(cuentaProvider).value;
    final usuario = ref.watch(sesionProvider);
    final discoteca = ref.watch(configuracionProvider).value?.nombreDiscoteca;
    final nombre = (cuenta?.nombre ?? usuario?.nombre ?? '').trim();
    final inicial =
        nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase();
    final abierta = discotecaAbierta(ahora);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        border: Border.all(color: Colores70zo.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Foto(url: cuenta?.foto, inicial: inicial),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _saludo(ahora),
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      nombre.isEmpty ? 'Administrador' : nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.headlineSmall,
                    ),
                    if (cuenta != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colores70zo.azul.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.account_circle_rounded,
                              size: 14,
                              color: Colores70zo.azul,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                cuenta.correo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colores70zo.azul,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colores70zo.superficieAlta,
              borderRadius: BorderRadius.circular(Radios70zo.pequeno),
            ),
            child: Row(
              children: [
                Icon(
                  abierta ? Icons.nightlife_rounded : Icons.storefront_rounded,
                  size: 18,
                  color: abierta ? Colores70zo.morado : Colores70zo.verde,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    [
                      if (discoteca != null && discoteca.trim().isNotEmpty)
                        discoteca.trim(),
                      abierta ? 'Noche en curso' : 'Discoteca cerrada',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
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

/// Foto de la cuenta de Google, o la inicial si no hay foto o internet.
class _Foto extends StatelessWidget {
  const _Foto({required this.url, required this.inicial});

  final String? url;
  final String inicial;

  @override
  Widget build(BuildContext context) {
    final letra = Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colores70zo.acentoClaro, Colores70zo.acento],
        ),
      ),
      child: Text(
        inicial,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 26,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    if (url == null) return letra;
    return ClipOval(
      child: Image.network(
        url!,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => letra,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reportes (acceso destacado)
// ---------------------------------------------------------------------------

class _TarjetaReportes extends StatelessWidget {
  const _TarjetaReportes();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: Colores70zo.acento.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        side: BorderSide(color: Colores70zo.acento.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        onTap: () => _abrir(context, '/mas/reportes'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colores70zo.acento,
                  borderRadius: BorderRadius.circular(Radios70zo.pequeno),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: Colors.black,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reportes', style: tema.textTheme.titleMedium),
                    Text(
                      'Ventas, ganancia, compras y lo que debes',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colores70zo.acento,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Estado de los datos: Google Drive, copias del celular y avisos
// ---------------------------------------------------------------------------

/// Verde si está bien, naranja si hay que mirarlo, gris si no aplica.
enum _Nivel { bien, atencion, neutro }

class _Chequeo {
  const _Chequeo({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.nivel,
    required this.alTocar,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final _Nivel nivel;
  final void Function(BuildContext context) alTocar;

  Color get color => switch (nivel) {
        _Nivel.bien => Colores70zo.verde,
        _Nivel.atencion => Colores70zo.naranja,
        _Nivel.neutro => Colores70zo.textoSecundario,
      };
}

class _EstadoDatos extends ConsumerWidget {
  const _EstadoDatos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final nube = ref.watch(nubeProvider);
    final respaldos = ref.watch(respaldosLocalesProvider);
    final avisos = ref.watch(preferenciasAvisosProvider).value;

    // Google Drive.
    final drive = _Chequeo(
      icono: nube.subiendo
          ? Icons.cloud_upload_rounded
          : nube.error != null
              ? Icons.cloud_off_rounded
              : Icons.cloud_done_rounded,
      titulo: 'Drive',
      detalle: nube.subiendo
          ? 'Guardando...'
          : nube.sinPermiso
              ? 'Dar permiso'
              : nube.error != null
                  ? 'Revisar'
                  : nube.pendiente
                      ? 'Por guardar'
                      : nube.ultimaSubida == null
                          ? 'Sin copia'
                          : _hace(nube.ultimaSubida!, ahora),
      nivel: nube.subiendo || (nube.pendiente && nube.error == null)
          ? _Nivel.neutro
          : nube.error != null || nube.ultimaSubida == null
              ? _Nivel.atencion
              : _Nivel.bien,
      alTocar: (context) {
        HapticFeedback.selectionClick();
        showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          // Por encima de la barra de abajo y con el alto que necesite.
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (_) => const _HojaDrive(),
        );
      },
    );

    // Copias guardadas en este dispositivo.
    final lista = respaldos.value ?? const [];
    final ultimo = lista.isEmpty ? null : lista.first.fecha;
    final celular = _Chequeo(
      icono: Icons.devices_rounded,
      titulo: 'Copias',
      detalle: respaldos.isLoading && !respaldos.hasValue
          ? 'Revisando...'
          : ultimo == null
              ? 'Sin copias'
              : _hace(ultimo, ahora),
      nivel: ultimo != null && ahora.difference(ultimo).inHours < 48
          ? _Nivel.bien
          : _Nivel.atencion,
      alTocar: (context) => _abrir(context, '/mas/respaldo'),
    );

    // Avisos de las 4 am (en el navegador no llegan: solo en el celular).
    final avisosActivos = avisos?.activos ?? true;
    final aviso = kIsWeb
        ? _Chequeo(
            icono: Icons.notifications_none_rounded,
            titulo: 'Avisos',
            detalle: 'En el celular',
            nivel: _Nivel.neutro,
            alTocar: (context) => _abrir(context, '/mas/ajustes'),
          )
        : _Chequeo(
            icono: avisosActivos
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            titulo: 'Avisos',
            detalle: avisosActivos ? 'Activos' : 'Apagados',
            nivel: avisosActivos ? _Nivel.bien : _Nivel.atencion,
            alTocar: (context) => _abrir(context, '/mas/ajustes'),
          );

    final chequeos = [drive, celular, aviso];
    final porRevisar =
        chequeos.where((c) => c.nivel == _Nivel.atencion).length;
    final todoBien = porRevisar == 0;
    final colorTitulo = todoBien ? Colores70zo.verde : Colores70zo.naranja;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        border: Border.all(
          color: todoBien
              ? Colores70zo.borde
              : Colores70zo.naranja.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                todoBien
                    ? Icons.verified_user_rounded
                    : Icons.error_outline_rounded,
                color: colorTitulo,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  todoBien
                      ? 'Tus datos están protegidos'
                      : porRevisar == 1
                          ? '1 cosa por revisar'
                          : '$porRevisar cosas por revisar',
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: colorTitulo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < chequeos.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _PildoraChequeo(chequeo: chequeos[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PildoraChequeo extends StatelessWidget {
  const _PildoraChequeo({required this.chequeo});

  final _Chequeo chequeo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = chequeo.color;
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(Radios70zo.pequeno),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        onTap: () => chequeo.alTocar(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(chequeo.icono, size: 20, color: color),
                  const Spacer(),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(chequeo.titulo, style: tema.textTheme.labelLarge),
              Text(
                chequeo.detalle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detalle de Google Drive: cuándo se guardó, guardar ahora y traer datos.
class _HojaDrive extends ConsumerStatefulWidget {
  const _HojaDrive();

  @override
  ConsumerState<_HojaDrive> createState() => _HojaDriveState();
}

class _HojaDriveState extends ConsumerState<_HojaDrive> {
  bool _trayendo = false;

  Future<void> _guardar() async {
    HapticFeedback.mediumImpact();
    await ref.read(nubeProvider.notifier).subir(pedir: true);
  }

  Future<void> _traer() async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.cloud_download_rounded),
        title: const Text('¿Traer los datos del Drive?'),
        content: const Text(
          'Lo que hay en este dispositivo se reemplaza por la última copia '
          'de tu Google Drive. Antes se guarda una copia aquí, por si '
          'acaso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Traer datos'),
          ),
        ],
      ),
    );
    if (!(seguro ?? false) || !mounted) return;

    setState(() => _trayendo = true);
    final mensajero = ScaffoldMessenger.of(context);
    String texto;
    try {
      final habia = await ref.read(nubeProvider.notifier).traer();
      texto = habia
          ? 'Listo: se trajeron tus datos de Google Drive.'
          : 'Tu Drive todavía no tiene datos de 70zo.';
    } on SinPermisoDrive {
      texto = 'Google pidió permiso. Vuelve a intentar y dale Permitir.';
    } catch (e) {
      texto = 'No se pudieron traer los datos: $e';
    }
    if (!mounted) return;
    setState(() => _trayendo = false);
    mensajero.showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nube = ref.watch(nubeProvider);
    final cuenta = ref.watch(cuentaProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();

    final (icono, color, estado) = nube.subiendo
        ? (Icons.cloud_upload_rounded, Colores70zo.azul, 'Guardando...')
        : nube.error != null
            ? (Icons.cloud_off_rounded, Colores70zo.naranja, nube.error!)
            : nube.pendiente
                ? (
                    Icons.schedule_rounded,
                    Colores70zo.textoSecundario,
                    'Hay cambios recientes: se guardan en unos segundos.',
                  )
                : nube.ultimaSubida == null
                    ? (
                        Icons.cloud_queue_rounded,
                        Colores70zo.naranja,
                        'Todavía no hay copia en tu Drive.',
                      )
                    : (
                        Icons.cloud_done_rounded,
                        Colores70zo.verde,
                        'Todo guardado ${_hace(nube.ultimaSubida!, ahora)}.',
                      );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Google Drive', style: tema.textTheme.titleLarge),
            if (cuenta != null)
              Text(
                '${cuenta.correo} · carpeta $carpetaDrive',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Radios70zo.pequeno),
              ),
              child: Row(
                children: [
                  Icon(icono, color: color),
                  const SizedBox(width: 12),
                  Expanded(child: Text(estado)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Cada cambio se guarda solo en tu Drive unos segundos después. '
              'Si usas 70zo en otro dispositivo con esta misma cuenta (por '
              'ejemplo, un iPad), los datos se juntan solos y no se pierde '
              'nada. Además se guarda una copia completa dos veces al día y '
              'una de cada noche (las últimas $nochesGuardadasEnDrive).',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: nube.subiendo || _trayendo ? null : _guardar,
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('Guardar ahora'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: nube.subiendo || _trayendo ? null : _traer,
              icon: _trayendo
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_download_rounded),
              label: Text(_trayendo ? 'Trayendo...' : 'Traer datos del Drive'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: nube.subiendo || _trayendo
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.go('/mas/respaldo');
                    },
              icon: const Icon(Icons.history_rounded),
              label: const Text('Volver a una noche anterior'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Administrar: ajustes y proveedores
// ---------------------------------------------------------------------------

class _FilaAdministrar extends ConsumerWidget {
  const _FilaAdministrar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configuracionProvider).value;
    final metodos = ref.watch(metodosPagoProvider).value;
    final proveedores = ref.watch(proveedoresProvider).value;

    final activosMetodos = metodos?.where((m) => m.activo).length;
    final textoAjustes = config == null
        ? 'Cargando...'
        : 'Corte ${etiquetaHora(config.horaCorteJornada)}';
    final ayudaAjustes = activosMetodos == null
        ? 'Discoteca, avisos y pagos'
        : '$activosMetodos formas de pago, avisos';

    final activosProveedores = proveedores?.where((p) => p.activo).length;
    final textoProveedores = activosProveedores == null
        ? 'Cargando...'
        : activosProveedores == 1
            ? '1 proveedor'
            : '$activosProveedores proveedores';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Mosaico(
              icono: Icons.tune_rounded,
              titulo: 'Ajustes',
              detalle: textoAjustes,
              ayuda: ayudaAjustes,
              ruta: '/mas/ajustes',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Mosaico(
              icono: Icons.storefront_rounded,
              titulo: 'Proveedores',
              detalle: textoProveedores,
              ayuda: 'Teléfonos y datos',
              ruta: '/inventario/proveedores',
            ),
          ),
        ],
      ),
    );
  }
}

class _Mosaico extends StatelessWidget {
  const _Mosaico({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.ayuda,
    required this.ruta,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final String ayuda;
  final String ruta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: Colores70zo.superficieMedia,
      borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        onTap: () => _abrir(context, ruta),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colores70zo.acento.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icono, color: Colores70zo.acento),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(titulo, style: tema.textTheme.titleMedium),
              Text(
                detalle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: Colores70zo.acento,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                ayuda,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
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
// Salir y versión
// ---------------------------------------------------------------------------

class _BotonSalir extends ConsumerStatefulWidget {
  const _BotonSalir();

  @override
  ConsumerState<_BotonSalir> createState() => _BotonSalirState();
}

class _BotonSalirState extends ConsumerState<_BotonSalir> {
  bool _saliendo = false;

  Future<void> _confirmar() async {
    HapticFeedback.mediumImpact();
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Sales de tu cuenta de Google. Tus datos quedan guardados en tu '
          'Drive y en este dispositivo: al volver a entrar con la misma '
          'cuenta, todo sigue igual.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (!(salir ?? false) || !mounted) return;

    setState(() => _saliendo = true);
    try {
      await ref.read(cuentaProvider.notifier).salir();
    } finally {
      if (mounted) setState(() => _saliendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendiente = ref.watch(nubeProvider).pendiente;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colores70zo.rojo,
          disabledForegroundColor: Colores70zo.rojo.withValues(alpha: 0.8),
          side: BorderSide(color: Colores70zo.rojo.withValues(alpha: 0.5)),
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: _saliendo ? null : _confirmar,
        icon: _saliendo
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colores70zo.rojo,
                ),
              )
            : const Icon(Icons.logout_rounded),
        label: Text(
          !_saliendo
              ? 'Cerrar sesión'
              : pendiente
                  ? 'Guardando en Drive y saliendo...'
                  : 'Cerrando sesión...',
        ),
      ),
    );
  }
}

class _Version extends StatelessWidget {
  const _Version();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          const Logo70zo(tamano: 56),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Discoteca',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: Colores70zo.texto,
                  ),
                ),
                TextSpan(
                  text: '70zo',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colores70zo.acento,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            kIsWeb ? 'Versión 1.2 · web' : 'Versión 1.2',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
              color: Colores70zo.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}
