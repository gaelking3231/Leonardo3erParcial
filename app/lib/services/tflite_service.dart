import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'image_service.dart';

class TfliteService {
  Interpreter? _interpreter;
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  /// Loads the TFLite model from assets.
  Future<void> loadModel() async {
    try {
      print("[INFO] Cargando modelo TFLite offline...");
      
      // Load interpreter with standard options
      final options = InterpreterOptions();
      // Use multi-threading to speed up CPU inference (e.g. 4 threads)
      options.threads = 4;
      
      _interpreter = await Interpreter.fromAsset(
        'assets/model.tflite',
        options: options,
      );
      
      _isModelLoaded = true;
      print("[OK] Modelo TFLite cargado correctamente offline.");
    } catch (e) {
      print("[X] Error al cargar el modelo TFLite: $e");
      _isModelLoaded = false;
      rethrow;
    }
  }

  /// Performs inference on the given image file.
  /// Returns the probability score (0.0 to 1.0) of Diabetic Retinopathy.
  Future<double> predictImage(File imageFile) async {
    if (_interpreter == null || !_isModelLoaded) {
      await loadModel();
    }

    try {
      print("[INFO] Preprocesando imagen para inferencia...");
      // 1. Preprocess image (Resize, Gaussian Blur, Ben Graham, normalization)
      final inputBuffer = await ImageService.preprocessImage(imageFile);

      // 2. Prepare output buffer: shape is [1, 1] for binary classification
      // represented as a 2D list in Dart
      final output = List.generate(1, (_) => List<double>.filled(1, 0.0));

      print("[INFO] Ejecutando inferencia offline en el dispositivo...");
      final startTime = DateTime.now();

      // 3. Run interpreter
      // Note: we reshape the flat Float32List to the expected 4D tensor shape [1, 224, 224, 3]
      _interpreter!.run(inputBuffer.reshape([1, 224, 224, 3]), output);

      final inferenceTime = DateTime.now().difference(startTime).inMilliseconds;
      print("[OK] Inferencia completada en ${inferenceTime}ms.");

      // 4. Retrieve prediction score
      final double score = output[0][0];
      print("[RESULT] Inferencia completada con Score: $score");
      
      return score;
    } catch (e) {
      print("[X] Error durante la inferencia: $e");
      rethrow;
    }
  }

  /// Closes the interpreter session.
  void dispose() {
    _interpreter?.close();
    _isModelLoaded = false;
  }
}
