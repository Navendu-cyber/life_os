import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageStorageService {
  ImageStorageService._();

  /// Compresses and copies an image to the local App Documents receipts directory,
  /// returning the local absolute filepath.
  static Future<String> saveReceipt(File file) async {
    final appDir = await getApplicationDocumentsDirectory();
    final receiptDir = Directory(p.join(appDir.path, 'receipts'));
    if (!await receiptDir.exists()) {
      await receiptDir.create(recursive: true);
    }

    final filename = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final targetPath = p.join(receiptDir.path, filename);

    try {
      // Compress image before saving to optimize storage
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70, // good balance of legibility and size
        format: CompressFormat.jpeg,
      );

      if (compressedFile != null) {
        return compressedFile.path;
      }
    } catch (e) {
      // Log error and fallback to copying original
      print('Image compression failed: $e. Falling back to copy original.');
    }

    // Fallback to copying the original file
    final copied = await file.copy(targetPath);
    return copied.path;
  }
}
