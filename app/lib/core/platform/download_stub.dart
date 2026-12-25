import 'dart:typed_data';

const bool canDownloadFiles = false;

Future<void> downloadBytes(Uint8List bytes, String fileName, String mimeType) async {
  throw UnsupportedError('File download is only available on the web build');
}
