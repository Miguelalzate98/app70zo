import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/adaptable.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

/// Formulario de proveedor. Devuelve null si se cancela.
Future<DatosProveedor?> pedirProveedor(
  BuildContext context, {
  Proveedor? inicial,
}) {
  return showDialog<DatosProveedor>(
    context: context,
    builder: (_) => _DialogoProveedor(inicial: inicial),
  );
}

class PantallaProveedores extends ConsumerWidget {
  const PantallaProveedores({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proveedores = ref.watch(proveedoresProvider);
    final repositorio = ref.read(proveedoresRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Proveedores')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Proveedor'),
        onPressed: () async {
          final datos = await pedirProveedor(context);
          if (datos == null || !context.mounted) return;
          await ejecutarConAviso(
            context,
            () => repositorio.crear(datos),
            mensajeExito: 'Proveedor agregado',
          );
        },
      ),
      body: proveedores.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) => lista.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Todavía no hay proveedores. Agrega a quienes les compras '
                    'el licor y las bebidas.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListaPorSecciones(
              padding: const EdgeInsets.only(bottom: 96),
              secciones: [
                Seccion.rejilla([
                  for (final proveedor in lista)
                    ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: Text(proveedor.nombre),
                      subtitle: Text(
                        [
                          if (proveedor.telefono != null) proveedor.telefono!,
                          if (proveedor.nit != null) 'NIT ${proveedor.nit}',
                          if (!proveedor.activo) 'Desactivado',
                        ].join(' · '),
                      ),
                      onTap: () async {
                        final datos =
                            await pedirProveedor(context, inicial: proveedor);
                        if (datos == null || !context.mounted) return;
                        await ejecutarConAviso(
                          context,
                          () => repositorio.actualizar(proveedor, datos),
                          mensajeExito: 'Proveedor actualizado',
                        );
                      },
                      trailing: Switch(
                        value: proveedor.activo,
                        onChanged: (activo) => ejecutarConAviso(
                          context,
                          () => repositorio.cambiarActivo(proveedor, activo),
                        ),
                      ),
                    ),
                ]),
              ],
            ),
      ),
    );
  }
}

class _DialogoProveedor extends StatefulWidget {
  const _DialogoProveedor({this.inicial});

  final Proveedor? inicial;

  @override
  State<_DialogoProveedor> createState() => _DialogoProveedorState();
}

class _DialogoProveedorState extends State<_DialogoProveedor> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.inicial?.nombre);
  late final _telefono =
      TextEditingController(text: widget.inicial?.telefono);
  late final _nit = TextEditingController(text: widget.inicial?.nit);
  late final _notas = TextEditingController(text: widget.inicial?.notas);

  @override
  void dispose() {
    for (final control in [_nombre, _telefono, _nit, _notas]) {
      control.dispose();
    }
    super.dispose();
  }

  void _aceptar() {
    if (!_formulario.currentState!.validate()) return;
    Navigator.of(context).pop(
      DatosProveedor(
        nombre: _nombre.text,
        telefono: _telefono.text,
        nit: _nit.text,
        notas: _notas.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.inicial == null ? 'Nuevo proveedor' : 'Editar proveedor'),
      content: SingleChildScrollView(
        child: Form(
          key: _formulario,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombre,
                autofocus: widget.inicial == null,
                decoration: const InputDecoration(labelText: 'Nombre'),
                textCapitalization: TextCapitalization.words,
                maxLength: 60,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Escribe el nombre.' : null,
              ),
              TextFormField(
                controller: _telefono,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
                maxLength: 20,
              ),
              TextFormField(
                controller: _nit,
                decoration: const InputDecoration(labelText: 'NIT (opcional)'),
                maxLength: 20,
              ),
              TextFormField(
                controller: _notas,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  hintText: 'Días de entrega, contacto, condiciones...',
                ),
                maxLength: 200,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _aceptar, child: const Text('Guardar')),
      ],
    );
  }
}
