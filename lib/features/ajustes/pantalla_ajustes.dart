import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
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
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('Nombre'),
                    subtitle: Text(c.nombreDiscoteca),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editarNombre(context, ref, c.nombreDiscoteca),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Hora de corte de la jornada'),
                    subtitle: Text(
                      '${etiquetaHora(c.horaCorteJornada)}. Lo que pase antes '
                          'de esa hora cuenta para la noche anterior.',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () =>
                        _elegirHoraCorte(context, ref, c.horaCorteJornada),
                  ),
                  const ListTile(
                    leading: Icon(Icons.attach_money),
                    title: Text('Moneda'),
                    subtitle: Text('Pesos colombianos (COP)'),
                  ),
                ],
              ),
            ),
          ]),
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
        title: const Text('¿A qué hora termina la noche?'),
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
      mensajeExito: 'Hora de corte actualizada',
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