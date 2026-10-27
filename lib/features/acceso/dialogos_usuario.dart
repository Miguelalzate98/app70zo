import 'package:flutter/material.dart';

import 'pin.dart';
import 'rol.dart';
import 'widgets_pin.dart';

class DatosNuevoUsuario {
  const DatosNuevoUsuario({
    required this.nombre,
    required this.rol,
    required this.pin,
  });

  final String nombre;
  final Rol rol;
  final String pin;
}

/// Formulario para agregar un usuario. Devuelve null si se cancela.
Future<DatosNuevoUsuario?> pedirNuevoUsuario(BuildContext context) {
  return showDialog<DatosNuevoUsuario>(
    context: context,
    builder: (_) => const _DialogoNuevoUsuario(),
  );
}

/// Pide un PIN nuevo dos veces. Devuelve null si se cancela.
Future<String?> pedirNuevoPin(BuildContext context, {required String nombre}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoNuevoPin(nombre: nombre),
  );
}

class _DialogoNuevoUsuario extends StatefulWidget {
  const _DialogoNuevoUsuario();

  @override
  State<_DialogoNuevoUsuario> createState() => _DialogoNuevoUsuarioState();
}

class _DialogoNuevoUsuarioState extends State<_DialogoNuevoUsuario> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _pin = TextEditingController();
  final _confirmacion = TextEditingController();
  Rol _rol = Rol.empleado;

  @override
  void dispose() {
    _nombre.dispose();
    _pin.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  void _aceptar() {
    if (!_formulario.currentState!.validate()) return;
    Navigator.of(context).pop(
      DatosNuevoUsuario(nombre: _nombre.text, rol: _rol, pin: _pin.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo usuario'),
      content: SingleChildScrollView(
        child: Form(
          key: _formulario,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombre,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nombre'),
                textCapitalization: TextCapitalization.words,
                maxLength: 40,
                validator: (valor) => (valor ?? '').trim().isEmpty
                    ? 'Escribe el nombre.'
                    : null,
              ),
              const SizedBox(height: 8),
              SegmentedButton<Rol>(
                segments: [
                  for (final rol in Rol.values)
                    ButtonSegment(value: rol, label: Text(rol.etiqueta)),
                ],
                selected: {_rol},
                onSelectionChanged: (seleccion) =>
                    setState(() => _rol = seleccion.first),
              ),
              const SizedBox(height: 8),
              CampoPin(
                controlador: _pin,
                etiqueta: 'PIN de $largoPin números',
                validador: (valor) => validarPin(valor ?? ''),
              ),
              CampoPin(
                controlador: _confirmacion,
                etiqueta: 'Repite el PIN',
                validador: (valor) =>
                    valor == _pin.text ? null : 'Los PIN no coinciden.',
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
        FilledButton(onPressed: _aceptar, child: const Text('Agregar')),
      ],
    );
  }
}

class _DialogoNuevoPin extends StatefulWidget {
  const _DialogoNuevoPin({required this.nombre});

  final String nombre;

  @override
  State<_DialogoNuevoPin> createState() => _DialogoNuevoPinState();
}

class _DialogoNuevoPinState extends State<_DialogoNuevoPin> {
  final _formulario = GlobalKey<FormState>();
  final _pin = TextEditingController();
  final _confirmacion = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  void _aceptar() {
    if (!_formulario.currentState!.validate()) return;
    Navigator.of(context).pop(_pin.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Nuevo PIN de ${widget.nombre}'),
      content: Form(
        key: _formulario,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CampoPin(
              controlador: _pin,
              etiqueta: 'PIN de $largoPin números',
              validador: (valor) => validarPin(valor ?? ''),
            ),
            CampoPin(
              controlador: _confirmacion,
              etiqueta: 'Repite el PIN',
              validador: (valor) =>
                  valor == _pin.text ? null : 'Los PIN no coinciden.',
            ),
          ],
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
