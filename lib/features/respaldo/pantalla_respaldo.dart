import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/plataforma/compartir_archivo.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../cuenta/cuenta_providers.dart';
import '../cuenta/servicio_drive.dart';
import 'formato_respaldo.dart';
import 'respaldo_providers.dart';
import 'servicio_respaldo.dart';

/// Copias de seguridad: en Google Drive (automáticas dos veces al día y
/// manuales), por noche y en este dispositivo. Solo administrador.
class PantallaRespaldo extends ConsumerStatefulWidget {
  const PantallaRespaldo({super.key});

  @override
  ConsumerState<PantallaRespaldo> createState() => _PantallaRespaldoState();
}

class _PantallaRespaldoState extends ConsumerState<PantallaRespaldo> {
  bool _trabajando = false;

  ServicioRespaldo get _servicio => ref.read(servicioRespaldoProvider);

  /// Guarda ya una copia completa: en el Google Drive de la cuenta y,
  /// además, en este dispositivo (por si no hay internet).
  Future<void> _guardarCopia() async {
    setState(() => _trabajando = true);
    final mensajero = ScaffoldMessenger.of(context);
    String texto;
    try {
      await _servicio.crear(automatico: false);
      ref.invalidate(respaldosLocalesProvider);
      final cuenta = ref.read(cuentaProvider).value;
      if (cuenta == null) {
        texto = 'Copia guardada en este dispositivo. Entra con Google para '
            'guardarla también en tu Drive.';
      } else {
        try {
          await ref.read(nubeProvider.notifier).guardarCopiaManual();
          texto = 'Copia guardada en el Google Drive de ${cuenta.correo}.';
        } on SinPermisoDrive {
          texto = 'Google pidió permiso. Toca otra vez y dale Permitir. '
              '(La copia quedó en este dispositivo.)';
        } catch (error) {
          texto = 'No se pudo guardar en el Drive: $error La copia quedó en '
              'este dispositivo.';
        }
      }
    } catch (error) {
      texto = 'No se pudo crear la copia: $error';
    }
    if (mounted) setState(() => _trabajando = false);
    mensajero.showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Trae del Drive una copia de seguridad y la restaura.
  Future<void> _restaurarDrive(RespaldoEnDrive copia) async {
    final bytes = await _bajarDelDrive(copia.id);
    if (bytes == null || !mounted) return;
    await _restaurar(bytes, ScaffoldMessenger.of(context));
    ref.invalidate(respaldosDriveProvider);
  }

  /// Baja una copia del Drive como archivo (para guardarla aparte).
  Future<void> _descargarDrive(RespaldoEnDrive copia) async {
    final bytes = await _bajarDelDrive(copia.id);
    if (bytes == null || !mounted) return;
    try {
      await compartirArchivo(
        bytes: bytes,
        nombre: nombreRespaldoDrive(copia.fecha, automatico: copia.automatico),
        tipo: 'application/octet-stream',
        asunto: 'Respaldo 70zo ${formatoFechaHora(copia.fecha)}',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo descargar: $error')),
      );
    }
  }

  Future<void> _borrarDrive(RespaldoEnDrive copia) async {
    final mensajero = ScaffoldMessenger.of(context);
    final seguro = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('¿Borrar esta copia del Drive?'),
        content: Text(
          'Copia del ${formatoFechaHora(copia.fecha)}. Va a la papelera de '
          'tu Google Drive, donde Google la guarda 30 días más.',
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
    if (seguro != true || !mounted) return;
    setState(() => _trabajando = true);
    try {
      await ref
          .read(servicioDriveProvider)
          .mandarAPapelera(copia.id, pedir: true);
      ref.invalidate(respaldosDriveProvider);
    } on SinPermisoDrive {
      mensajero.showSnackBar(
        const SnackBar(
          content: Text('Google pidió permiso. Toca otra vez y dale Permitir.'),
        ),
      );
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo borrar: $error')),
      );
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  /// Baja un archivo del Drive (puede pedir permiso a Google).
  Future<List<int>?> _bajarDelDrive(String id) async {
    final mensajero = ScaffoldMessenger.of(context);
    setState(() => _trabajando = true);
    try {
      return await ref.read(servicioDriveProvider).bajarPorId(id, pedir: true);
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
    return null;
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
    final bytes = await _bajarDelDrive(copia.id);
    if (bytes == null || !mounted) return;
    await _restaurar(bytes, ScaffoldMessenger.of(context));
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
    final cuenta = ref.watch(cuentaProvider).value;
    final gris = tema.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Respaldo')),
      body: ListaPorSecciones(
        padding: const EdgeInsets.all(16),
        secciones: [
          Seccion([
            _Explicacion(correo: cuenta?.correo),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _trabajando ? null : _guardarCopia,
              icon: _trabajando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  cuenta == null
                      ? 'Guardar copia en este dispositivo'
                      : 'Guardar copia en Google Drive',
                ),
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
            _CopiasSeguridadDrive(
              habilitado: !_trabajando,
              conCuenta: cuenta != null,
              onRestaurar: _restaurarDrive,
              onDescargar: _descargarDrive,
              onBorrar: _borrarDrive,
            ),
            const SizedBox(height: 24),
          ]),
          // Lo que casi nunca se necesita, guardado en un solo lugar.
          Seccion.ancha([
            Theme(
              data: tema.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: const Icon(Icons.tune_rounded),
                title: const Text('Opciones avanzadas'),
                subtitle: Text(
                  'Copias de cada noche y copias guardadas en este equipo.',
                  style: tema.textTheme.bodySmall?.copyWith(color: gris),
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                childrenPadding: const EdgeInsets.only(bottom: 16),
                children: [
                  _CopiasDrive(
                    habilitado: !_trabajando,
                    onRestaurar: _restaurarNoche,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Guardadas en este equipo',
                    style: tema.textTheme.titleMedium,
                  ),
                  Text(
                    'Por si no hay internet. Cada día se guarda una automática '
                    '(se conservan las últimas $respaldosAutomaticosGuardados) '
                    'y las manuales (las últimas $respaldosManualesGuardados).',
                    style: tema.textTheme.bodySmall?.copyWith(color: gris),
                  ),
                  const SizedBox(height: 8),
                  locales.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => Text('No se pudieron leer: $error'),
                    data: (lista) => lista.isEmpty
                        ? const Text('Todavía no hay copias en este equipo.')
                        : Column(
                            children: [
                              for (final archivo in lista)
                                _FilaRespaldo(
                                  archivo: archivo,
                                  habilitado: !_trabajando,
                                  onCompartir: () =>
                                      _servicio.compartir(archivo),
                                  onRestaurar: () => _restaurarLocal(archivo),
                                  onBorrar: () => _borrar(archivo),
                                ),
                            ],
                          ),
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

/// Qué se guarda y dónde.
class _Explicacion extends StatelessWidget {
  const _Explicacion({required this.correo});

  final String? correo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gris = tema.colorScheme.onSurfaceVariant;
    if (correo == null) {
      return Text(
        'No has entrado con Google: las copias solo quedan en este '
        'dispositivo. Entra con tu cuenta de Google para que todo se guarde '
        'también en tu Drive.',
        style: TextStyle(color: gris),
      );
    }

    Widget punto(IconData icono, String texto) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, size: 18, color: Colores70zo.verde),
              const SizedBox(width: 10),
              Expanded(child: Text(texto, style: TextStyle(color: gris))),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Todo se guarda en el Google Drive de '),
              TextSpan(
                text: correo,
                style: TextStyle(
                  color: tema.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(text: ', en la carpeta "$carpetaDrive":'),
            ],
          ),
          style: TextStyle(color: gris),
        ),
        punto(
          Icons.sync_rounded,
          'Tus datos, unos segundos después de cada cambio.',
        ),
        punto(
          Icons.schedule_rounded,
          'Una copia completa automática dos veces al día: una en la mañana '
          'y otra en la tarde o noche. Se hace mientras la app esté abierta '
          'en algún dispositivo con esta cuenta.',
        ),
        punto(
          Icons.touch_app_outlined,
          'Las copias que guardes tú con el botón de abajo.',
        ),
      ],
    );
  }
}

/// Copias de seguridad completas en el Drive (automáticas y manuales).
class _CopiasSeguridadDrive extends ConsumerStatefulWidget {
  const _CopiasSeguridadDrive({
    required this.habilitado,
    required this.conCuenta,
    required this.onRestaurar,
    required this.onDescargar,
    required this.onBorrar,
  });

  final bool habilitado;
  final bool conCuenta;
  final void Function(RespaldoEnDrive copia) onRestaurar;
  final void Function(RespaldoEnDrive copia) onDescargar;
  final void Function(RespaldoEnDrive copia) onBorrar;

  @override
  ConsumerState<_CopiasSeguridadDrive> createState() =>
      _CopiasSeguridadDriveState();
}

class _CopiasSeguridadDriveState extends ConsumerState<_CopiasSeguridadDrive> {
  /// Cuántas se muestran antes de "Ver todas".
  static const _primeras = 8;
  bool _todas = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gris = tema.colorScheme.onSurfaceVariant;
    final copias = ref.watch(respaldosDriveProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Copias de seguridad',
                style: tema.textTheme.titleMedium,
              ),
            ),
            if (widget.conCuenta)
              IconButton(
                tooltip: 'Actualizar',
                onPressed: () => ref.invalidate(respaldosDriveProvider),
                icon: const Icon(Icons.refresh_rounded),
              ),
          ],
        ),
        Text(
          'Automáticas: 2 al día, se conservan las de los últimos '
          '${respaldosAutomaticosEnDrive ~/ 2} días. Manuales: las últimas '
          '$respaldosManualesEnDrive.',
          style: tema.textTheme.bodySmall?.copyWith(color: gris),
        ),
        const SizedBox(height: 8),
        if (!widget.conCuenta)
          Text(
            'Entra con Google para guardar copias en tu Drive.',
            style: TextStyle(color: gris),
          )
        else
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
                  await ref.read(servicioDriveProvider).respaldos(pedir: true);
                } catch (_) {}
                ref.invalidate(respaldosDriveProvider);
              },
            ),
            data: (lista) {
              if (lista.isEmpty) {
                return Text(
                  'Todavía no hay copias. La primera automática se guarda en '
                  'unos minutos, o toca "Guardar copia en Google Drive".',
                  style: TextStyle(color: gris),
                );
              }
              final visibles =
                  _todas ? lista : lista.take(_primeras).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final copia in visibles)
                    _FilaCopiaDrive(
                      copia: copia,
                      habilitado: widget.habilitado,
                      onRestaurar: () => widget.onRestaurar(copia),
                      onDescargar: () => widget.onDescargar(copia),
                      onBorrar: () => widget.onBorrar(copia),
                    ),
                  if (lista.length > _primeras)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() => _todas = !_todas),
                        child: Text(
                          _todas ? 'Ver menos' : 'Ver todas (${lista.length})',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _FilaCopiaDrive extends StatelessWidget {
  const _FilaCopiaDrive({
    required this.copia,
    required this.habilitado,
    required this.onRestaurar,
    required this.onDescargar,
    required this.onBorrar,
  });

  final RespaldoEnDrive copia;
  final bool habilitado;
  final VoidCallback onRestaurar;
  final VoidCallback onDescargar;
  final VoidCallback onBorrar;

  @override
  Widget build(BuildContext context) {
    final partes = [
      copia.automatico ? 'Automática' : 'Manual',
      if (copia.bytes != null) '${(copia.bytes! / 1024).ceil()} KB',
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        copia.automatico ? Icons.schedule : Icons.cloud_done_outlined,
      ),
      title: Text(formatoFechaHora(copia.fecha)),
      subtitle: Text(partes.join(' · ')),
      trailing: PopupMenuButton<String>(
        enabled: habilitado,
        onSelected: (opcion) {
          switch (opcion) {
            case 'restaurar':
              onRestaurar();
            case 'descargar':
              onDescargar();
            default:
              onBorrar();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'restaurar', child: Text('Restaurar')),
          PopupMenuItem(value: 'descargar', child: Text('Descargar')),
          PopupMenuItem(value: 'borrar', child: Text('Borrar')),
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
    final tipo = archivo.deCuenta
        ? 'Al cambiar de cuenta'
        : archivo.automatico
            ? 'Automático'
            : archivo.antesDeRestaurar
                ? 'Antes de restaurar'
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
