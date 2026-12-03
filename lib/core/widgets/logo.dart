import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logo_app.dart';
import '../theme/tema.dart';

/// Archivo del logo de la discoteca (declarado en pubspec.yaml).
const rutaLogo = 'assets/logo/logo.png';

/// El logo de la discoteca: el dorado de 70zo o el que se eligió en
/// Ajustes (cambia al instante en todas las pantallas). Con [brillo] tiene
/// un resplandor ámbar alrededor, para pantallas grandes como la de
/// entrada.
class Logo70zo extends StatelessWidget {
  const Logo70zo({super.key, this.tamano = 48, this.brillo = false});

  final double tamano;
  final bool brillo;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Uint8List?>(
      valueListenable: logoActual,
      builder: (context, propio, _) => _conBrillo(_imagen(propio)),
    );
  }

  Widget _imagen(Uint8List? propio) {
    // Si algo falla con el archivo, muestra el nombre en vez de nada.
    Widget nombre(BuildContext context, Object error, StackTrace? stack) =>
        SizedBox(
          width: tamano,
          height: tamano,
          child: Center(
            child: Text(
              '70zo',
              style: TextStyle(
                color: Colores70zo.acentoTexto,
                fontWeight: FontWeight.w900,
                fontSize: tamano * 0.3,
              ),
            ),
          ),
        );

    if (propio != null) {
      return Image.memory(
        propio,
        width: tamano,
        height: tamano,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: nombre,
      );
    }
    return Image.asset(
      rutaLogo,
      width: tamano,
      height: tamano,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: nombre,
    );
  }

  Widget _conBrillo(Widget imagen) {
    if (!brillo) return imagen;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colores70zo.acento.withValues(alpha: 0.35),
            blurRadius: tamano * 0.35,
            spreadRadius: tamano * 0.02,
          ),
        ],
      ),
      child: imagen,
    );
  }
}

/// El logo para poner en los PDF (reportes y cierres). null si no se pudo
/// leer, y el PDF sale igual sin logo.
Future<pw.MemoryImage?> logoParaPdf() async {
  final propio = logoActual.value;
  if (propio != null) return pw.MemoryImage(propio);
  try {
    final datos = await rootBundle.load(rutaLogo);
    return pw.MemoryImage(datos.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}
