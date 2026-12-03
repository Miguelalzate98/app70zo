import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logo_app.dart';
import '../../core/theme/modo_claro.dart';
import '../../core/widgets/logo.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../avisos/servicio_avisos.dart';
import 'ajustes_providers.dart';

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuracion = ref.watch(configuracionProvider);

    final tema = Theme.of(context);

    final identidad = configuracion.when(
      loading: () => const _Cargando(),
      error: (error, _) => _ErrorCarga('$error'),
      data: (c) => _FilaLogo(
        nombre: c.nombreDiscoteca,
        onNombre: () => _editarNombre(context, ref, c.nombreDiscoteca),
      ),
    );

    final horario = _Tarjeta(
      icono: Icons.schedule_rounded,
      titulo: kIsWeb ? 'Horario' : 'Horario y avisos',
      ayuda: 'Cuándo empieza cada noche y qué días abre la discoteca.',
      children: [
        configuracion.when(
          loading: () => const _Cargando(),
          error: (error, _) => _ErrorCarga('$error'),
          data: (c) => Material(
            color: tema.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _elegirHoraCorte(context, ref, c.horaCorteJornada),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'La noche empieza a las',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lo que se registre antes cuenta para la noche '
                            'anterior.',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: tema.colorScheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        etiquetaHora(c.horaCorteJornada),
                        style: TextStyle(
                          color: tema.colorScheme.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const SeccionAvisos(),
      ],
    );

    final claro = ref.watch(modoClaroProvider);
    final apariencia = _Tarjeta(
      icono: Icons.contrast_rounded,
      titulo: 'Apariencia',
      ayuda: 'Oscuro para la noche; claro para usar de día o con mucha luz. '
          'Se guarda solo en este equipo.',
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Oscuro'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Claro'),
              ),
            ],
            selected: {claro},
            showSelectedIcon: false,
            onSelectionChanged: (valor) =>
                ref.read(modoClaroProvider.notifier).cambiar(valor.first),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: LayoutBuilder(
        builder: (context, limites) {
          // Computador: la discoteca y la apariencia a la izquierda; el
          // horario a la derecha.
          if (limites.maxWidth >= 900) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        identidad,
                        const SizedBox(height: 16),
                        apariencia,
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(child: horario),
                ],
              ),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  identidad,
                  const SizedBox(height: 16),
                  horario,
                  const SizedBox(height: 16),
                  apariencia,
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _editarNombre(
      BuildContext context,
      WidgetRef ref,
      String actual,
      ) async {
    final nuevo = await pedirTexto(
      context,
      titulo: 'Nombre de la discoteca',
      inicial: actual,
      etiqueta: 'Nombre',
    );
    if (nuevo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(configuracionRepositoryProvider).cambiarNombre(nuevo),
      mensajeExito: 'Nombre actualizado',
    );
  }

  Future<void> _elegirHoraCorte(
      BuildContext context,
      WidgetRef ref,
      int actual,
      ) async {
    final hora = await showDialog<int>(
      context: context,
      builder: (contextoDialogo) => SimpleDialog(
        title: const Text('¿A qué hora empieza la noche?'),
        children: [
          for (final h in horasCortePermitidas)
            SimpleDialogOption(
              onPressed: () => Navigator.of(contextoDialogo).pop(h),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: h == actual ? const Icon(Icons.check, size: 20) : null,
                  ),
                  Text(etiquetaHora(h)),
                ],
              ),
            ),
        ],
      ),
    );
    if (hora == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(configuracionRepositoryProvider).cambiarHoraCorte(hora),
      mensajeExito: 'Hora actualizada',
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorCarga extends StatelessWidget {
  const _ErrorCarga(this.mensaje);

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'No se pudieron cargar los datos: $mensaje',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
/// El logo de toda la app: se ve en Inicio, en el menú, en la entrada, en
/// la pantalla de carga, en Más y en los PDF.
class _FilaLogo extends StatefulWidget {
  const _FilaLogo({required this.nombre, required this.onNombre});

  final String nombre;
  final VoidCallback onNombre;

  @override
  State<_FilaLogo> createState() => _FilaLogoState();
}

class _FilaLogoState extends State<_FilaLogo> {
  bool _trabajando = false;

  Future<void> _opciones() async {
    final propio = logoActual.value != null;
    final opcion = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Logo70zo(tamano: 96, brillo: true),
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Elegir una imagen'),
              subtitle: const Text(
                'Mejor un PNG cuadrado con el fondo transparente.',
              ),
              onTap: () => Navigator.of(contexto).pop('elegir'),
            ),
            if (propio)
              ListTile(
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('Volver al logo de 70zo'),
                onTap: () => Navigator.of(contexto).pop('original'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (opcion) {
      case 'elegir':
        await _elegir();
      case 'original':
        await _volverAlOriginal();
    }
  }

  Future<void> _elegir() async {
    final mensajero = ScaffoldMessenger.of(context);
    final archivos = await FilePicker.pickFiles(type: FileType.image);
    if (archivos.isEmpty || !mounted) return;
    setState(() => _trabajando = true);
    Uint8List? logo;
    try {
      logo = await prepararLogo(await archivos.first.readAsBytes());
    } on FormatException catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo leer la imagen: $error')),
      );
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
    if (logo == null || !mounted) return;

    final usar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Usar este logo?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.memory(logo!, width: 160, height: 160, fit: BoxFit.contain),
            const SizedBox(height: 16),
            const Text(
              'Se cambia en toda la app y en tus otros dispositivos con esta '
              'misma cuenta.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Usar este logo'),
          ),
        ],
      ),
    );
    if (usar != true) return;
    await cambiarLogo(logo);
    mensajero.showSnackBar(
      const SnackBar(content: Text('Logo actualizado en toda la app')),
    );
  }

  Future<void> _volverAlOriginal() async {
    final mensajero = ScaffoldMessenger.of(context);
    await cambiarLogo(null);
    mensajero.showSnackBar(
      const SnackBar(content: Text('Volvió el logo de 70zo')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ValueListenableBuilder<Uint8List?>(
      valueListenable: logoActual,
      builder: (context, propio, _) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tema.colorScheme.outlineVariant),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              tema.colorScheme.primary.withValues(alpha: 0.20),
              tema.colorScheme.surfaceContainerLow,
            ],
          ),
        ),
        child: Row(
          children: [
            Tooltip(
              message: 'Cambiar logo',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _trabajando ? null : _opciones,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Logo70zo(tamano: 88, brillo: true),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tema.colorScheme.primary,
                          border: Border.all(
                            color: tema.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: _trabajando
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: tema.colorScheme.onPrimary,
                                ),
                              )
                            : Icon(
                                Icons.photo_camera_rounded,
                                size: 15,
                                color: tema.colorScheme.onPrimary,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TU DISCOTECA',
                    style: tema.textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.4,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    propio == null
                        ? 'Con el logo de 70zo. Pon el tuyo y se verá en toda '
                            'la app.'
                        : 'Tu logo se ve en toda la app.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: widget.onNombre,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Cambiar nombre'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _trabajando ? null : _opciones,
                        icon: const Icon(Icons.image_outlined, size: 18),
                        label: const Text('Cambiar logo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una parte de Ajustes, en su propia tarjeta con ícono.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.icono,
    required this.titulo,
    required this.ayuda,
    required this.children,
  });

  final IconData icono;
  final String titulo;
  final String ayuda;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tema.colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: tema.colorScheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      ayuda,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
