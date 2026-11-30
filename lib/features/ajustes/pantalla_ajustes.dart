import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/logo_app.dart';
import '../../core/widgets/logo.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../../core/widgets/adaptable.dart';
import '../avisos/servicio_avisos.dart';
import 'ajustes_providers.dart';

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuracion = ref.watch(configuracionProvider);
    final metodos = ref.watch(metodosPagoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListaPorSecciones(
        padding: const EdgeInsets.only(bottom: 32),
        secciones: [
          Seccion([
            const _Encabezado('Discoteca'),
            configuracion.when(
              loading: () => const _Cargando(),
              error: (error, _) => _ErrorCarga('$error'),
              data: (c) => Column(
                children: [
                  const _FilaLogo(),
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('Nombre'),
                    subtitle: Text(c.nombreDiscoteca),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editarNombre(context, ref, c.nombreDiscoteca),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('La noche empieza a las'),
                    subtitle: Text(
                      '${etiquetaHora(c.horaCorteJornada)}. Lo que se registre '
                          'antes de esa hora cuenta para la noche anterior.',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () =>
                        _elegirHoraCorte(context, ref, c.horaCorteJornada),
                  ),
                  // En el navegador no llegan avisos: aquí solo quedan los
                  // días que abre la discoteca.
                  if (kIsWeb) const SeccionAvisos(),
                ],
              ),
            ),
          ]),
          if (!kIsWeb)
            Seccion([
              const _Encabezado('Avisos'),
              const SeccionAvisos(),
            ]),
          Seccion([
            const _Encabezado('Métodos de pago'),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Se usan al cerrar la noche para registrar cuánto dinero entró '
                    'por cada medio. Toca uno para cambiarle el nombre.',
              ),
            ),
            metodos.when(
              loading: () => const _Cargando(),
              error: (error, _) => _ErrorCarga('$error'),
              data: (lista) => Column(
                children: [
                  for (final metodo in lista)
                    ListTile(
                      leading: Icon(
                        Icons.payments_outlined,
                        color: metodo.activo
                            ? null
                            : Theme.of(context).disabledColor,
                      ),
                      title: Text(metodo.nombre),
                      subtitle: metodo.activo ? null : const Text('Desactivado'),
                      onTap: () => _renombrarMetodo(context, ref, metodo),
                      trailing: Switch(
                        value: metodo.activo,
                        onChanged: (activo) => ejecutarConAviso(
                          context,
                              () => ref
                              .read(metodosPagoRepositoryProvider)
                              .cambiarActivo(metodo, activo),
                        ),
                      ),
                    ),
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Agregar método de pago'),
                    onTap: () => _agregarMetodo(context, ref),
                  ),
                ],
              ),
            ),
          ]),
        ],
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

  Future<void> _agregarMetodo(BuildContext context, WidgetRef ref) async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Nuevo método de pago',
      etiqueta: 'Nombre (por ejemplo, Daviplata)',
      largoMaximo: 30,
    );
    if (nombre == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(metodosPagoRepositoryProvider).crear(nombre),
      mensajeExito: 'Método de pago agregado',
    );
  }

  Future<void> _renombrarMetodo(
      BuildContext context,
      WidgetRef ref,
      MetodoPago metodo,
      ) async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Renombrar método de pago',
      inicial: metodo.nombre,
      etiqueta: 'Nombre',
      largoMaximo: 30,
    );
    if (nombre == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(metodosPagoRepositoryProvider).renombrar(metodo, nombre),
      mensajeExito: 'Método de pago actualizado',
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        texto.toUpperCase(),
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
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
  const _FilaLogo();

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
    return ValueListenableBuilder<Uint8List?>(
      valueListenable: logoActual,
      builder: (context, propio, _) => ListTile(
        leading: const SizedBox(
          width: 40,
          height: 40,
          child: Logo70zo(tamano: 40),
        ),
        title: const Text('Logo'),
        subtitle: Text(
          propio == null
              ? 'El de 70zo. Toca para poner el de tu discoteca.'
              : 'Personalizado. Se ve en toda la app.',
        ),
        trailing: _trabajando
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.edit_outlined),
        onTap: _trabajando ? null : _opciones,
      ),
    );
  }
}
