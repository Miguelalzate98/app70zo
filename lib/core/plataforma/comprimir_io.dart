import 'dart:io';

List<int> comprimirGzip(List<int> bytes) => gzip.encode(bytes);

List<int> descomprimirGzip(List<int> bytes) => gzip.decode(bytes);
