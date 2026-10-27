import 'package:flutter/material.dart';

/// Pide un texto en un cuadro de diálogo. Devuelve null si se cancela.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  String inicial = '',
  String etiqueta = '',
  int largoMaximo = 60,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoTexto(
      titulo: titulo,
      inicial: inicial,
      etiqueta: etiqueta,
      largoMaximo: largoMaximo,
    ),
  );
}

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({
    required this.titulo,
    required this.inicial,
    required this.etiqueta,
    required this.largoMaximo,
  });

  final String titulo;
  final String inicial;
  final String etiqueta;
  final int largoMaximo;

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final TextEditingController _control =
      TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  void _aceptar() => Navigator.of(context).pop(_control.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _control,
        autofocus: true,
        maxLength: widget.largoMaximo,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: widget.etiqueta),
        onSubmitted: (_) => _aceptar(),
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
