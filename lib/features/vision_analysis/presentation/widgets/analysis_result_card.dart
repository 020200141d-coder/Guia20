import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../domain/entities/craft_analysis_entity.dart';

class AnalysisResultCard extends StatelessWidget {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;

  const AnalysisResultCard({
    super.key,
    this.analysis,
    required this.isAnalyzing,
  });

  @override
  Widget build(BuildContext context) {
    // Estado inicial: esperando foto
    if (analysis == null && !isAnalyzing) {
      return const Center(
        child: Text(
          'Toca un botón para analizar la artesanía',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Estado: analizando sin texto aún
    if (isAnalyzing && (analysis?.analysisText.isEmpty ?? true)) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Gemini está analizando la artesanía...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Estado: mostrando análisis (con o sin streaming)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Chip indicador del modo de análisis
        if (analysis != null)
          Chip(
            label: Text(
              analysis!.isQuick
                  ? '⚡ Análisis rápido'
                  : analysis!.mode == AnalysisMode.custom
                      ? '❓ Pregunta libre'
                      : '🔍 Análisis detallado',
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.teal.shade50,
          ),
        const SizedBox(height: 8),
        // Resultado en Markdown
        MarkdownBody(
          data: analysis?.analysisText ?? "",
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(fontSize: 15, height: 1.5),
            h2: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
            listBullet: const TextStyle(fontSize: 15),
          ),
        ),
        // Cursor parpadeante durante el streaming
        if (analysis?.isStreaming == true)
          const Text(
            "▌",
            style: TextStyle(color: Colors.teal, fontSize: 18),
          ),
      ],
    );
  }
}