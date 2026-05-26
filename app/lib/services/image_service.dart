import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ImageService {
  /// Preprocesses an image using the Ben Graham filter matching the Python implementation.
  /// 1. Decodes and resizes the image to 224x224.
  /// 2. Applies a Gaussian blur (radius ~10).
  /// 3. Computes: processed = 4 * raw - 4 * blur + 128.
  /// 4. Masks out the outer black circle to eliminate border artifacts.
  /// 5. Normalizes pixels from [0, 255] to [-1.0, 1.0] as a Float32List.
  static Future<Float32List> preprocessImage(File imageFile) async {
    // 1. Read bytes and decode image
    final bytes = await imageFile.readAsBytes();
    final originalImage = img.decodeImage(bytes);
    if (originalImage == null) {
      throw Exception("No se pudo decodificar la imagen.");
    }

    // 2. Resize to 224x224 (required by MobileNetV2)
    final resized = img.copyResize(originalImage, width: 224, height: 224);

    // 3. Clone and apply Gaussian Blur (equivalent to sigmaX=10 in Python)
    final blurred = img.gaussianBlur(resized, radius: 10);

    // 4. Create Float32List buffer for normalized pixels (shape: 1x224x224x3)
    final Float32List imageAsList = Float32List(1 * 224 * 224 * 3);
    int pixelIndex = 0;

    // Apply Ben Graham formula & Circular Mask
    final double center = 224 / 2;
    final double maxDistSquared = (224 * 0.48) * (224 * 0.48);

    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixelSrc = resized.getPixel(x, y);
        final pixelBlur = blurred.getPixel(x, y);

        // Circular Mask Check
        final double dx = x - center;
        final double dy = y - center;
        final double distSquared = dx * dx + dy * dy;

        double rVal = 0.0;
        double gVal = 0.0;
        double bVal = 0.0;

        if (distSquared <= maxDistSquared) {
          // Ben Graham Formula: 4 * img - 4 * blur + 128
          final double rawR = (4 * pixelSrc.r - 4 * pixelBlur.r + 128).clamp(0.0, 255.0).toDouble();
          final double rawG = (4 * pixelSrc.g - 4 * pixelBlur.g + 128).clamp(0.0, 255.0).toDouble();
          final double rawB = (4 * pixelSrc.b - 4 * pixelBlur.b + 128).clamp(0.0, 255.0).toDouble();

          // MobileNetV2 normalization: scale [0, 255] to [-1.0, 1.0]
          rVal = (rawR / 127.5) - 1.0;
          gVal = (rawG / 127.5) - 1.0;
          bVal = (rawB / 127.5) - 1.0;
        } else {
          // Outside circle is pure black in normalized range: 0.0 scaled would be -1.0
          rVal = -1.0;
          gVal = -1.0;
          bVal = -1.0;
        }

        // Write to Float32List in RGB format
        imageAsList[pixelIndex++] = rVal;
        imageAsList[pixelIndex++] = gVal;
        imageAsList[pixelIndex++] = bVal;
      }
    }

    return imageAsList;
  }
}
