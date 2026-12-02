import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Abre la cámara a pantalla completa y devuelve el primer código de
/// barras que lee (o null si se cierra sin leer nada).
Future<String?> leerCodigoBarras(BuildContext context) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const _Lector(),
    ),
  );
}

/// Botón con el ícono de la cámara para leer un código de barras.
class BotonLeerCodigo extends StatelessWidget {
  const BotonLeerCodigo({super.key, required this.onCodigo});

  final ValueChanged<String> onCodigo;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Leer código de barras',
      icon: const Icon(Icons.qr_code_scanner_rounded),
      onPressed: () async {
        final codigo = await leerCodigoBarras(context);
        if (codigo != null && codigo.isNotEmpty) onCodigo(codigo);
      },
    );
  }
}

class _Lector extends StatefulWidget {
  const _Lector();

  @override
  State<_Lector> createState() => _LectorState();
}

class _LectorState extends State<_Lector> {
  final _control = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.itf,
      BarcodeFormat.qrCode,
    ],
  );
  bool _listo = false;

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  void _alDetectar(BarcodeCapture captura) {
    if (_listo) return;
    for (final codigo in captura.barcodes) {
      final valor = codigo.rawValue;
      if (valor != null && valor.trim().isNotEmpty) {
        _listo = true;
        Navigator.of(context).pop(valor.trim());
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Apunta al código de barras'),
        actions: [
          IconButton(
            tooltip: 'Linterna',
            icon: const Icon(Icons.flashlight_on_rounded),
            onPressed: () => _control.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _control,
            onDetect: _alDetectar,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No se pudo abrir la cámara. Revisa que la app tenga '
                  'permiso para usarla.\n\n(${error.errorCode.name})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          // Recuadro guía.
          IgnorePointer(
            child: Center(
              child: Container(
                width: 280,
                height: 160,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 48,
            child: Text(
              'Pon el código dentro del recuadro. Se lee solo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
