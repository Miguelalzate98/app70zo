import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/formato.dart';

/// Lee un valor escrito con separadores de miles ("12.500" -> 12500).
int? leerEntero(String texto) {
  final digitos = texto.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitos.isEmpty) return null;
  return int.parse(digitos);
}

/// Mientras se escribe, pone los puntos de miles: 12500 -> 12.500
class FormateadorMiles extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return const TextEditingValue();
    if (digitos.length > 10) return oldValue;
    final texto = separarMiles(int.parse(digitos));
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// Campo para escribir pesos, con los puntos de miles automáticos.
class CampoPesos extends StatelessWidget {
  const CampoPesos({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.ayuda,
    this.onChanged,
    this.validador,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final String? ayuda;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validador;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixText: r'$ ',
        helperText: ayuda,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FormateadorMiles()],
      onChanged: onChanged,
      validator: validador,
    );
  }
}

/// Campo para escribir un número entero positivo (cantidades).
class CampoEntero extends StatelessWidget {
  const CampoEntero({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.ayuda,
    this.sufijo,
    this.onChanged,
    this.validador,
    this.textInputAction,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final String? ayuda;
  final String? sufijo;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validador;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: etiqueta,
        helperText: ayuda,
        suffixText: sufijo,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(7),
      ],
      textInputAction: textInputAction,
      onChanged: onChanged,
      validator: validador,
    );
  }
}
