import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../cuenta/cuenta_providers.dart';
import '../cuenta/servicio_drive.dart';
import 'formato_respaldo.dart';
import 'respaldo_providers.dart';
import 'servicio_respaldo.dart';

/// Copias de seguridad: crear, compartir y restaurar. Solo administrador.
class PantallaRespaldo extends ConsumerStatefulWidget {
  const PantallaRespaldo({super.key});

  @override
  ConsumerState<PantallaRespaldo> createState() => _PantallaRespaldoState();
}

class _PantallaRespaldoState extends ConsumerState<PantallaRespaldo> {
  bool _trabajando = false;

  ServicioRespaldo get _servicio => ref.read(servicioRespaldoProvider);

  Future<void> _crearYCompartir() async {
    setState(() => _trabajando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final respaldo = await _servicio.crear(automatico: false);
      ref.invalidate(respaldosLocalesProvider);
      await _servicio.compartir(respaldo);
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo crear el respaldo: $error')),
      );
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  Future<void> _restaurarDesdeArchivo() async {
    final mensajero = ScaffoldMessenger.of(context);
    final archivos = await FilePicker.pickFiles();
    if (archivos.isEmpty) return;
    // Funciona igual en el celular y en el navegador (donde el archivo no
    // tiene una ruta en el disco).
    final bytes = await archivos.first.readAsBytes();
    await _restaurar(bytes, mensajero);
  }

  Future<void> _restaurarLocal(ArchivoRespaldo archivo) async {
    final mensajero = ScaffoldMessenger.of(context);
    final bytes = await _servicio.leerBytes(archivo);
    await _restaurar(bytes, mensajero);
  }

  /// Trae del Drive la copia de una noche y la restaura (con la misma
  /// pregunta y la misma copia de seguridad que cualquier respaldo).
  Future<void> _restaurarNoche(CopiaNoche copia) async {
    final mensajero = ScaffoldMessenger.of(context);
    setState(() => _trabajando = true);
    List<int>? bytes;
    try {
      bytes = await ref
          .read(servicioDriveProvider)
          .bajarPorId(copia.id, pedir: true);
    } on SinPermisoDrive {
      mensajero.showSnackBar(
        const SnackBar(
          content: Text('Google pidió permiso. Toca otra vez y dale Permitir.'),
        ),
      );
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo traer la copia: $error')),
      );
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
    if (bytes == null || !mounted) return;
    await _restaurar(bytes, mensajero);
    ref.invalidate(copiasNochesProvider);
  }

  Future<void> _restaurar(
    List<int> bytes,
    ScaffoldMessengerState mensajero,
  ) async {
    final Respaldo respaldo;
    try {
      respaldo = await _servicio.leer(bytes);
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
      return;
    }
    if (!mounted) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Restaurar este respaldo?'),
        content: Text(
          '${respaldo.discoteca.isEmpty ? 'Respaldo' : respaldo.discoteca}\n'
          'Creado el ${formatoFechaHora(respaldo.creado)}\n\n'
          '${respaldo.filas('productos')} productos · '
          '${respaldo.filas('movimientos')} movimientos · '
          '${respaldo.filas('cierres')} cierres · '
          '${respaldo.filas('compras')} compras\n\n'
          'TODOS los datos actuales se reemplazarán por los del respaldo, '
          'también en tu Google Drive y en tus otros dispositivos. Antes se '
          'guardará una copia de lo que hay ahora.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _trabajando = true);
    try {
      await _servicio.restaurar(respaldo);
      await ref.read(cuentaProvider.notifier).reabrirSesion();
      // Estos datos reemplazan lo del Drive y llegan igual a tus otros
      // dispositivos.
      await ref.read(nubeProvider.notifier).despuesDeRestaurar();
      ref.invalidate(respaldosLocalesProvider);
      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'Respaldo restaurado. En unos segundos queda guardado también '
            'en tu Google Drive.',
          ),
        ),
      );
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo restaurar: $error')),
      );
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  Future<void> _borrar(ArchivoRespaldo archivo) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('¿Borrar esta copia?'),
        content: Text(
          'Copia del ${formatoFechaHora(archivo.fecha)}. Esta copia no se '
          'puede recuperar después.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(contexto).colorScheme.error,
            ),
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (seguro != true) return;
    await _servicio.borrar(archivo);
    ref.invalidate(respaldosLocalesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final locales = ref.watch(respaldosLocalesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Respaldo')),
      body: ListaPorSecciones(
        padding: const EdgeInsets.all(16),
        secciones: [
          Seccion([
            Text(
              'Tus datos ya se guardan solos en tu Google Drive. Aquí están, '
              'además, las copias guardadas en este dispositivo. También puedes '
              'crear una y enviarla por WhatsApp o correo.',
              style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _trabajando ? null : _crearYCompartir,
              icon: _trabajando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.backup_outlined),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Crear respaldo y guardarlo'),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _trabajando ? null : _restaurarDesdeArchivo,
              icon: const Icon(Icons.restore),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Restaurar desde un archivo'),
              ),
            ),
            const SizedBox(height: 24),
          ]),
          Seccion([
            _CopiasDrive(
              habilitado: !_trabajando,
              onRestaurar: _restaurarNoche,
            ),
            const SizedBox(height: 24),
          ]),
          Seccion([
            Text(
              'Guardados en este dispositivo',
              style: tema.textTheme.titleMedium,
            ),
            Text(
              'Cada día la app guarda un respaldo automático y conserva los '
              'últimos $respaldosAutomaticosGuardados.',
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            locales.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text('No se pudieron leer: $error'),
              data: (lista) => lista.isEmpty
                  ? const Text('Todavía no hay respaldos.')
                  : Column(
                      children: [
                        for (final archivo in lista)
                          _FilaRespaldo(
                            archivo: archivo,
                            habilitado: !_trabajando,
                            onCompartir: () => _servicio.compartir(archivo),
                            onRestaurar: () => _restaurarLocal(archivo),
                            onBorrar: () => _borrar(archivo),
                          ),
                      ],
                    ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _FilaRespaldo extends StatelessWidget {
  const _FilaRespaldo({
    required this.archivo,
    required this.habilitado,
    required this.onCompartir,
    required this.onRestaurar,
    required this.onBorrar,
  });

  final ArchivoRespaldo archivo;
  final bool habilitado;
  final VoidCallback onCompartir;
  final VoidCallback onRestaurar;
  final VoidCallback onBorrar;

  @override
  Widget build(BuildContext context) {
    final kb = (archivo.bytes / 1024).ceil();
    final deCuenta = archivo.nombre.startsWith('cuenta_');
    final tipo = deCuenta
        ? 'Al cambiar de cuenta'
        : archivo.automatico
            ? 'Automático'
            : 'Manual';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        archivo.automatico ? Icons.schedule : Icons.backup_outlined,
      ),
      title: Text(formatoFechaHora(archivo.fecha)),
      subtitle: Text(
        '$tipo · $kb KB',
      ),
      trailing: PopupMenuButton<String>(
        enabled: habilitado,
        onSelected: (opcion) {
          switch (opcion) {
            case 'compartir':
              onCompartir();
            case 'restaurar':
              onRestaurar();
            default:
              onBorrar();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'compartir', child: Text('Compartir')),
          PopupMenuItem(value: 'restaurar', child: Text('Restaurar')),
          PopupMenuItem(value: 'borrar', child: Text('Borrar')),
        ],
      ),
    );
  }
}

/// Copias de las últimas noches guardadas en Google Drive: sirven para
/// volver a cómo estaba todo al final de una noche.
class _CopiasDrive extends ConsumerWidget {
  const _CopiasDrive({required this.habilitado, required this.onRestaurar});

  final bool habilitado;
  final void Function(CopiaNoche copia) onRestaurar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final copias = ref.watch(copiasNochesProvider);
    final gris = tema.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'En tu Google Drive, por noche',
                style: tema.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Actualizar',
              onPressed: () => ref.invalidate(copiasNochesProvider),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        Text(
          'Cómo quedó todo al final de cada noche. Se guardan las últimas '
          '$nochesGuardadasEnDrive. Si algo se borró o se cambió por error, '
          'vuelve a una noche anterior.',
          style: tema.textTheme.bodySmall?.copyWith(color: gris),
        ),
        const SizedBox(height: 8),
        copias.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cloud_off_rounded),
            title: Text(
              error is SinPermisoDrive
                  ? 'Google pide permiso para ver tus copias.'
                  : 'No se pudieron ver las copias (¿hay internet?).',
            ),
            subtitle: const Text('Toca para intentar otra vez.'),
            onTap: () async {
              try {
                await ref
                    .read(servicioDriveProvider)
                    .copiasDeNoches(pedir: true);
              } catch (_) {}
              ref.invalidate(copiasNochesProvider);
            },
          ),
          data: (lista) => lista.isEmpty
              ? Text(
                  'Todavía no hay copias por noche. La primera se guarda sola '
                  'con el próximo cambio que hagas.',
                  style: TextStyle(color: gris),
                )
              : Column(
                  children: [
                    for (final copia in lista)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.nightlife_rounded),
                        title: Text(nombreJornada(copia.noche)),
                        subtitle: Text(
                          [
                            if (copia.modificado != null)
                              'Guardada ${formatoFechaHora(copia.modificado!)}',
                            if (copia.bytes != null)
                              '${(copia.bytes! / 1024).ceil()} KB',
                          ].join(' · '),
                        ),
                        trailing: TextButton(
                          onPressed:
                              habilitado ? () => onRestaurar(copia) : null,
                          child: const Text('Volver'),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
