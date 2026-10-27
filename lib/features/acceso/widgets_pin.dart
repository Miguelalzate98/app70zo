import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pin.dart';

/// Círculos que muestran cuántos números del PIN se han marcado.
class PuntosPin extends StatelessWidget {
  const PuntosPin({super.key, required this.cantidad});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < largoPin; i++)
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < cantidad ? color : Colors.transparent,
              border: Border.all(color: color, width: 2),
            ),
          ),
      ],
    );
  }
}

/// Teclado numérico grande, fácil de usar con poca luz.
class TecladoPin extends StatelessWidget {
  const TecladoPin({
    super.key,
    required this.onDigito,
    required this.onBorrar,
    this.habilitado = true,
  });

  final ValueChanged<String> onDigito;
  final VoidCallback onBorrar;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    const filas = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final fila in filas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tecla in fila)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: _Tecla(
                      tecla: tecla,
                      habilitado: habilitado,
                      onDigito: onDigito,
                      onBorrar: onBorrar,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tecla extends StatelessWidget {
  const _Tecla({
    required this.tecla,
    required this.habilitado,
    required this.onDigito,
    required this.onBorrar,
  });

  final String tecla;
  final bool habilitado;
  final ValueChanged<String> onDigito;
  final VoidCallback onBorrar;

  @override
  Widget build(BuildContext context) {
    const tamano = 72.0;
    if (tecla.isEmpty) return const SizedBox(width: tamano, height: tamano);

    final esBorrar = tecla == '<';
    return SizedBox(
      width: tamano,
      height: tamano,
      child: esBorrar
          ? IconButton(
              onPressed: habilitado ? onBorrar : null,
              icon: const Icon(Icons.backspace_outlined),
              tooltip: 'Borrar',
            )
          : FilledButton.tonal(
              onPressed: habilitado ? () => onDigito(tecla) : null,
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
                textStyle: Theme.of(context).textTheme.headlineSmall,
              ),
              child: Text(tecla),
            ),
    );
  }
}

/// Campo de texto para escribir un PIN nuevo dentro de un formulario.
class CampoPin extends StatelessWidget {
  const CampoPin({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.validador,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final FormFieldValidator<String>? validador;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(labelText: etiqueta, counterText: ''),
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: largoPin,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: validador,
    );
  }
}
