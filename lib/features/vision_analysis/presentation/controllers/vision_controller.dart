import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../domain/usecases/analyze_image_usecase.dart';

class VisionState {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;
  final String? error;

  const VisionState({this.analysis, this.isAnalyzing = false, this.error});

  VisionState copyWith({
    CraftAnalysisEntity? analysis,
    bool? isAnalyzing,
    String? error,
  }) {
    return VisionState(
      analysis: analysis ?? this.analysis,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      error: error,
    );
  }
}

class VisionNotifier extends StateNotifier<VisionState> {
  final AnalyzeImageUseCase _analyze;
  final AskAboutImageUseCase _ask;
  final _uuid = const Uuid();
  late final GenerativeModel _model;

  VisionNotifier(this._analyze, this._ask) : super(const VisionState()) {
    const apiKey = 'AIzaSyDdIMm7n9jB5bK1Pj4cD3wuN3ON3C2UM2s';
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 1024,
      ),
    );
  }

  Future<Uint8List> _readImageBytes(String imagePath) async =>
      await File(imagePath).readAsBytes();

  Future<void> compareImages({
    required String imagePath1,
    required String imagePath2,
    required String question,
  }) async {
    state = state.copyWith(isAnalyzing: true, error: null);
    
    final bytes1 = await _readImageBytes(imagePath1);
    final bytes2 = await _readImageBytes(imagePath2);
    
    final content = [
      Content.text(question),
      Content.data('image/jpeg', bytes1),
      Content.data('image/jpeg', bytes2),
    ];
    
    final response = await _model.generateContent(content);
    final text = response.text ?? 'No se pudo completar la comparación';
    
    final analysis = CraftAnalysisEntity(
      id: _uuid.v4(),
      imagePath: imagePath1,
      analysisText: text,
      mode: AnalysisMode.custom,
      analyzedAt: DateTime.now(),
      isStreaming: false,
      customQuestion: question,
    );
    
    state = state.copyWith(analysis: analysis, isAnalyzing: false);
  }

  Future<void> analyzeImage({
    required String imagePath,
    required AnalysisMode mode,
    String? productContext,
  }) async {
    state = state.copyWith(isAnalyzing: true, error: null);
    final bytes = await _readImageBytes(imagePath);

    var analysis = CraftAnalysisEntity(
      id: _uuid.v4(),
      imagePath: imagePath,
      analysisText: '',
      mode: mode,
      analyzedAt: DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(analysis: analysis);

    String accumulated = "";
    await for (final chunk in _analyze(AnalyzeImageParams(
      imageBytes: bytes,
      mode: mode,
      productContext: productContext,
    ))) {
      chunk.fold(
        (f) {
          state = state.copyWith(
            analysis: analysis.copyWith(
              analysisText: "Error: ${f.message}",
              isStreaming: false,
            ),
            isAnalyzing: false,
            error: f.message,
          );
        },
        (token) {
          accumulated += token;
          state = state.copyWith(
            analysis: analysis.copyWith(analysisText: accumulated),
          );
        },
      );
    }

    state = state.copyWith(
      analysis: analysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      ),
      isAnalyzing: false,
    );
  }

  Future<void> askAboutImage({
    required String imagePath,
    required String question,
  }) async {
    state = state.copyWith(isAnalyzing: true, error: null);
    final bytes = await _readImageBytes(imagePath);

    var analysis = CraftAnalysisEntity(
      id: _uuid.v4(),
      imagePath: imagePath,
      analysisText: '',
      mode: AnalysisMode.custom,
      analyzedAt: DateTime.now(),
      isStreaming: true,
      customQuestion: question,
    );

    state = state.copyWith(analysis: analysis);

    String accumulated = "";
    await for (final chunk in _ask(AskAboutImageParams(
      imageBytes: bytes,
      question: question,
    ))) {
      chunk.fold(
        (f) => state = state.copyWith(
          analysis: analysis.copyWith(
            analysisText: "Error: ${f.message}",
            isStreaming: false,
          ),
          isAnalyzing: false,
          error: f.message,
        ),
        (token) {
          accumulated += token;
          state = state.copyWith(
            analysis: analysis.copyWith(analysisText: accumulated),
          );
        },
      );
    }

    state = state.copyWith(
      analysis: analysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      ),
      isAnalyzing: false,
    );
  }

  void reset() => state = const VisionState();
  void clearError() => state = state.copyWith(error: null);
}

final visionProvider = StateNotifierProvider.autoDispose<VisionNotifier, VisionState>(
  (ref) => VisionNotifier(
    sl<AnalyzeImageUseCase>(),
    sl<AskAboutImageUseCase>(),
  ),
);