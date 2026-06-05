import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/craft_analysis_entity.dart';
import '../repositories/image_analysis_repository.dart';

// Parámetros para el análisis de imagen
class AnalyzeImageParams {
  final Uint8List imageBytes;
  final AnalysisMode mode;
  final String? productContext;

  const AnalyzeImageParams({
    required this.imageBytes,
    required this.mode,
    this.productContext,
  });
}

// Use Case: analizar imagen con modo predefinido
class AnalyzeImageUseCase {
  final ImageAnalysisRepository repository;

  const AnalyzeImageUseCase(this.repository);

  Stream<Either<Failure, String>> call(AnalyzeImageParams params) =>
      repository.analyzeImage(
        imageBytes: params.imageBytes,
        mode: params.mode,
        productContext: params.productContext,
      );
}

// Parámetros para pregunta libre
class AskAboutImageParams {
  final Uint8List imageBytes;
  final String question;

  const AskAboutImageParams({
    required this.imageBytes,
    required this.question,
  });
}

// Use Case: pregunta libre sobre la imagen
class AskAboutImageUseCase {
  final ImageAnalysisRepository repository;

  const AskAboutImageUseCase(this.repository);

  Stream<Either<Failure, String>> call(AskAboutImageParams params) =>
      repository.askAboutImage(
        imageBytes: params.imageBytes,
        question: params.question,
      );
}