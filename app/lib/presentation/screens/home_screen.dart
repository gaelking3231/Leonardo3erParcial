import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../core/theme/app_theme.dart';
import '../../services/tflite_service.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  final TfliteService tfliteService;

  const HomeScreen({super.key, required this.tfliteService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _selectedImage;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al seleccionar imagen: $e"),
          backgroundColor: AppTheme.alertColor,
        ),
      );
    }
  }

  Future<void> _startInference() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Small artificial delay for visual scanning feedback
      await Future.delayed(const Duration(seconds: 2));
      
      final score = await widget.tfliteService.predictImage(_selectedImage!);
      
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              imageFile: _selectedImage!,
              probabilityScore: score,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error durante el análisis: $e"),
            backgroundColor: AppTheme.alertColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "OculoScreen DR",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: AppTheme.primaryColor),
            onPressed: () => _showAboutDialog(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background soft glow circles
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.secondaryColor.withOpacity(0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Academic Header Card
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: AppTheme.primaryColor.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "INTEGRADOR DE INGENIERÍA - TESE",
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.primaryColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Tamizaje Preliminar de Fondo de Ojo",
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Circular Preview Area with Glowing Borders
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Scanner Radar Glow
                      if (_isAnalyzing)
                        SpinKitRipple(
                          color: AppTheme.primaryColor,
                          size: 270,
                        ),
                      // Main Frame Outer Ring
                      Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedImage != null
                                ? AppTheme.primaryColor.withOpacity(0.8)
                                : AppTheme.textSecondary.withOpacity(0.2),
                            width: 3,
                          ),
                          boxShadow: _selectedImage != null
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withOpacity(0.15),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [],
                        ),
                        child: ClipOval(
                          child: _selectedImage != null
                              ? Image.file(
                                  _selectedImage!,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: AppTheme.surfaceColor,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 56,
                                        color: AppTheme.textSecondary.withOpacity(0.6),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Ninguna imagen cargada",
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontSize: 13,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Resolución sugerida: 224x224",
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontSize: 10,
                                              color: AppTheme.textSecondary.withOpacity(0.5),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                      // Scanner Line Animation
                      if (_isAnalyzing)
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 200.0),
                          duration: const Duration(seconds: 2),
                          builder: (context, value, child) {
                            return Positioned(
                              top: 20 + value,
                              left: 20,
                              right: 20,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      AppTheme.primaryColor.withOpacity(0.8),
                                      Colors.transparent,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryColor.withOpacity(0.4),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                // Actions Selector Row
                if (!_isAnalyzing)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined, size: 20),
                          label: const Text("Galería"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withOpacity(0.12)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 20),
                          label: const Text("Cámara"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.08),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withOpacity(0.05)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                // Analize Button with Gradient Glow
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: _selectedImage != null && !_isAnalyzing
                        ? const LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                          )
                        : null,
                    boxShadow: _selectedImage != null && !_isAnalyzing
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.2),
                              blurRadius: 16,
                              spreadRadius: 1,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: ElevatedButton(
                    onPressed: _selectedImage != null && !_isAnalyzing ? _startInference : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedImage != null ? Colors.transparent : AppTheme.surfaceColor,
                      disabledBackgroundColor: AppTheme.surfaceColor.withOpacity(0.5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isAnalyzing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SpinKitRing(
                                color: AppTheme.primaryColor,
                                size: 24,
                                lineWidth: 2.5,
                              ),
                              SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  "PROCESANDO...",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    letterSpacing: 0.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            "ANALIZAR CON INTELIGENCIA ARTIFICIAL",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppTheme.surfaceColor,
        title: Row(
          children: [
            const Icon(Icons.science_outlined, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(
              "Ficha Técnica",
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(context, "Arquitectura Base", "MobileNetV2 Transfer Learning"),
            _buildInfoRow(context, "Preprocesamiento", "Filtro Ben Graham + Circular Mask"),
            _buildInfoRow(context, "Precisión Global", "95.0% Accuracy"),
            _buildInfoRow(context, "Sensibilidad / Recall", "94.09% (Evita Falsos Negativos)"),
            _buildInfoRow(context, "Motor de Inferencia", "TensorFlow Lite Offline"),
            _buildInfoRow(context, "Formato del Modelo", "Cuantizado (Float16/Dynamic Range)"),
            _buildInfoRow(context, "Peso del Modelo", "2.73 MB (Optimizado localmente)"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cerrar", style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: AppTheme.primaryColor,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                ),
          ),
          const Divider(height: 12, color: Colors.white10),
        ],
      ),
    );
  }
}
