import 'package:archive/archive.dart';

List<int> comprimirGzip(List<int> bytes) {
  final comprimido = GZipEncoder().encode(bytes);
  if (comprimido == null) {
    throw StateError('No se pudieron comprimir los datos.');
  }
  return comprimido;
}

List<int> descomprimirGzip(List<int> bytes) =>
    GZipDecoder().decodeBytes(bytes);
