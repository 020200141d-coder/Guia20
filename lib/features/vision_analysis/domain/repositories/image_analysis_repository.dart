import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../entities/craft_analysis_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class ImageAnalysisRepository {
  // Analizar imagen con modo predefinido (quick o detailed)
  Stream<Either<Failure, String>> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  });

  // Hacer una pregunta libre sobre la imagen
  Stream<Either<Failure, String>> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  });

  // Guardar análisis en Firestore
  Future<Either<Failure, Unit>> saveAnalysis({
    required String userId,
    required CraftAnalysisEntity analysis,
  });

  // Recuperar historial de análisis del usuario
  Future<Either<Failure, List<CraftAnalysisEntity>>> getAnalysisHistory(
    String userId,
  );
}