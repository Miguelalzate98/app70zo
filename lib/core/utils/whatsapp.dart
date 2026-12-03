import 'package:url_launcher/url_launcher.dart';

/// Número listo para WhatsApp (solo dígitos, con indicativo del país), o
/// null si el teléfono no sirve.
///
/// Un celular colombiano de 10 dígitos (empieza por 3) recibe el 57
/// adelante. Si ya trae indicativo (con + o 57), se deja como está.
String? numeroWhatsApp(String? telefono) {
  if (telefono == null) return null;
  final digitos = telefono.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitos.length < 7) return null;
  if (telefono.trim().startsWith('+')) return digitos;
  if (digitos.length == 10 && digitos.startsWith('3')) return '57$digitos';
  return digitos;
}

/// Abre WhatsApp con el chat de [numero] y el [texto] ya escrito. Sin
/// número, WhatsApp deja elegir a quién mandarlo.
/// Devuelve false si no se pudo abrir.
Future<bool> abrirWhatsApp(String? numero, String texto) async {
  final enlace = Uri.https('wa.me', '/${numero ?? ''}', {'text': texto});
  try {
    return await launchUrl(enlace, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
