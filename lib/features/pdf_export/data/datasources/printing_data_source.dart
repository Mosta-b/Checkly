import 'dart:typed_data';

import 'package:printing/printing.dart';

/// Thin wrapper over the `printing` plugin (system print dialog / share sheet).
class PrintingDataSource {
  Future<bool> printPdf(Uint8List bytes, String name) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: name);

  Future<void> sharePdf(Uint8List bytes, String fileName) =>
      Printing.sharePdf(bytes: bytes, filename: fileName);
}
