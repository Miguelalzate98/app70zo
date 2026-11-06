import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

import '../theme/tema.dart';

/// Archivo del logo de la discoteca (declarado en pubspec.yaml).
const rutaLogo = 'assets/logo/logo.png';

/// El logo dorado de 70zo. Con [brillo] tiene un resplandor ámbar
/// alrededor, para pantallas grandes como la de entrada.
class Logo70zo extends StatelessWidget {
  const Logo70zo({super.key, this.tamano = 48, this.brillo = false});

  final double tamano;
  final bool brillo;

  @override
  Widget build(BuildContext context) {
    final imagen = Image.asset(
      rutaLogo,
      width: tamano,
      height: tamano,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      // Si algo falla con el archivo, muestra el nombre en vez de nada.
      errorBuilder: (context, error, stack) => SizedBox(
        width: tamano,
        height: tamano,
        child: Center(
          child: Text(
            '70zo',
            style: TextStyle(
              color: Colores70zo.acento,
              fontWeight: FontWeight.w900,
              fontSize: tamano * 0.3,
            ),
          ),
        ),
      ),
    );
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
  try {
    final datos = await rootBundle.load(rutaLogo);
    return pw.MemoryImage(datos.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}