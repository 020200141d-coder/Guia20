import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/craft_analysis_entity.dart';
import '../repositories/image_analysis_repository.dart';

class AnalyzeBatchParams {
  final List<Uint8List> imagesBytesList;
  final AnalysisMode mode;

  const AnalyzeBatchParams({
    required this.imagesBytesList,
    required this.mode,
  });
}

class AnalyzeBatchUseCase {
  final ImageAnalysisRepository repository;

  const AnalyzeBatchUseCase(this.repository);

  Future<List<Either<Failure, String>>> call(AnalyzeBatchParams params) async {
    // Limitar a máximo 5 imágenes
    final limitedList = params.imagesBytesList.take(5).toList();
    
    // Crear lista de futures para ejecutar en paralelo
    final futures = limitedList.map((bytes) {
      return repository
          .analyzeImage(
            imageBytes: bytes,
            mode: params.mode,
            productContext: null,
          )
          .first; // Tomar solo el primer elemento del stream
    }).toList();

    // Ejecutar todos en paralelo
    final results = await Future.wait(futures);
    return results;
  }
}