import 'dart:io';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../core/theme/app_theme.dart';

class ResultScreen extends StatelessWidget {
  final File imageFile;
  final double probabilityScore;

  const ResultScreen({
    super.key,
    required this.imageFile,
    required this.probabilityScore,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasDiabeticRetinopathy = probabilityScore > 0.5;
    final double confidencePercentage = hasDiabeticRetinopathy ? probabilityScore : (1.0 - probabilityScore);
    
    // Theme configurations depending on the result class
    final Color resultColor = hasDiabeticRetinopathy ? AppTheme.alertColor : AppTheme.accentColor;
    final String resultTitle = hasDiabeticRetinopathy 
        ? "CARACTERÍSTICAS COMPATIBLES CON RD" 
        : "SIN HALLAZGOS APARENTES (NORMAL)";
    final IconData resultIcon = hasDiabeticRetinopathy 
        ? Icons.warning_amber_rounded 
        : Icons.check_circle_outline_rounded;
    final String resultDescription = hasDiabeticRetinopathy
        ? "El análisis automatizado detectó patrones estructurales en el fondo de ojo compatibles con la presencia de exudados, microaneurismas o hemorragias."
        : "El sistema no identificó alteraciones patológicas significativas en los vasos sanguíneos o en la superficie de la retina analizada.";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Resultado del Tamizaje",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Circular confidence score indicator
              Center(
                child: CircularPercentIndicator(
                  radius: 100.0,
                  lineWidth: 14.0,
                  percent: confidencePercentage,
                  animation: true,
                  animationDuration: 1200,
                  curve: Curves.easeOutCubic,
                  circularStrokeCap: CircularStrokeCap.round,
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${(confidencePercentage * 100).toStringAsFixed(1)}%",
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      Text(
                        "Confianza",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                  backgroundColor: AppTheme.surfaceColor,
                  progressColor: resultColor,
                ),
              ),
              const SizedBox(height: 32),
              
              // Diagnostic Tag Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: resultColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: resultColor.withOpacity(0.05),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(resultIcon, color: resultColor, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            resultTitle,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: resultColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 0.2,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      resultDescription,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textPrimary.withOpacity(0.9),
                            fontSize: 14,
                            height: 1.5,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // TESE Medical Disclaimer Card (Strict Ethics Requirement)
              Card(
                color: const Color(0xFF1E293B).withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Colors.white.withOpacity(0.06),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.gavel_rounded,
                            color: Colors.amber.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "DESCARGO DE RESPONSABILIDAD MÉDICA",
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.amber.shade600,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Este software es un prototipo experimental para el screening preliminar y tamizaje desarrollado como Proyecto Integrador en el Tecnológico de Estudios Superiores de Ecatepec (TESE).",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Los análisis aquí provistos son indicativos de correspondencias matemáticas en texturas de fondo de ojo y NO sustituyen un diagnóstico clínico, examen oftalmológico o criterio de un especialista cualificado. Por favor, consulte a su médico especialista de inmediato.",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Back Button to scan again
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text("ANALIZAR OTRA IMAGEN"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
