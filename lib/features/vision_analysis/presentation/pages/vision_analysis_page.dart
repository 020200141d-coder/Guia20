import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/vision_controller.dart';
import '../widgets/analysis_result_card.dart';
import '../widgets/image_question_bar.dart';
import '../widgets/publish_button.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../../../core/providers/firebase_providers.dart';

class VisionAnalysisPage extends ConsumerStatefulWidget {
  final String imagePath;
  final String? productContext;

  const VisionAnalysisPage({
    super.key,
    required this.imagePath,
    this.productContext,
  });

  @override
  ConsumerState<VisionAnalysisPage> createState() => _VisionAnalysisPageState();
}

class _VisionAnalysisPageState extends ConsumerState<VisionAnalysisPage> {
  String? _secondImagePath;
  bool _isComparing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(visionProvider.notifier).analyzeImage(
            imagePath: widget.imagePath,
            mode: AnalysisMode.quick,
            productContext: widget.productContext,
          );
    });
  }

  Future<void> _selectSecondImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _secondImagePath = pickedFile.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final visionState = ref.watch(visionProvider);
    final authState = ref.watch(authStateProvider);
    final userId = authState.valueOrNull?.uid ?? '';

    ref.listen<VisionState>(visionProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Análisis de Artesanía')),
      body: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(widget.imagePath), fit: BoxFit.cover),
                Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: _ModeSelector(
                    isAnalyzing: visionState.isAnalyzing,
                    onQuick: () => ref.read(visionProvider.notifier).analyzeImage(
                          imagePath: widget.imagePath,
                          mode: AnalysisMode.quick,
                        ),
                    onDetailed: () => ref.read(visionProvider.notifier).analyzeImage(
                          imagePath: widget.imagePath,
                          mode: AnalysisMode.detailed,
                        ),
                  ),
                ),
                // Botón Comparar - VISIBLE (círculo morado)
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.purple,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.compare_arrows, color: Colors.white, size: 20),
                      onPressed: _isComparing ? null : () async {
                        setState(() => _isComparing = true);
                        if (_secondImagePath == null) {
                          await _selectSecondImage();
                        }
                        if (_secondImagePath != null) {
                          await ref.read(visionProvider.notifier).compareImages(
                            imagePath1: widget.imagePath,
                            imagePath2: _secondImagePath!,
                            question: 'Compara estas dos artesanías: ¿cuál tiene mejor calidad de acabado?',
                          );
                        }
                        setState(() => _isComparing = false);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: AnalysisResultCard(
                      analysis: visionState.analysis,
                      isAnalyzing: visionState.isAnalyzing,
                    ),
                  ),
                ),
                ImageQuestionBar(
                  isLoading: visionState.isAnalyzing,
                  onAsk: (question) =>
                      ref.read(visionProvider.notifier).askAboutImage(
                            imagePath: widget.imagePath,
                            question: question,
                          ),
                ),
                // Botón Publicar producto
                if (visionState.analysis != null && 
                    visionState.analysis!.analysisText.isNotEmpty &&
                    !visionState.isAnalyzing && !_isComparing)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: PublishButton(
                      imagePath: widget.imagePath,
                      aiDescription: visionState.analysis!.analysisText,
                      userId: userId,
                      onSuccess: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Producto publicado en catálogo')),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  final bool isAnalyzing;
  final VoidCallback onQuick;
  final VoidCallback onDetailed;

  const _ModeSelector({
    required this.isAnalyzing,
    required this.onQuick,
    required this.onDetailed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: isAnalyzing ? null : onQuick,
            icon: const Icon(Icons.flash_on, size: 16),
            label: const Text('Análisis rápido'),
            style: FilledButton.styleFrom(backgroundColor: Colors.teal),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: isAnalyzing ? null : onDetailed,
            icon: const Icon(Icons.analytics, size: 16),
            label: const Text('Análisis detallado'),
            style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
          ),
        ),
      ],
    );
  }
}