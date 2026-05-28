import 'package:equatable/equatable.dart';

enum PhotoSource {
  camera,
  gallery,
}

class CapturedPhotoEntity extends Equatable {

  final String localPath;
  final int fileSizeBytes;
  final DateTime capturedAt;
  final PhotoSource source;
  final String? productId;

  const CapturedPhotoEntity({
    required this.localPath,
    required this.fileSizeBytes,
    required this.capturedAt,
    required this.source,
    this.productId,
  });

  // ══ Regla de negocio: máximo 5 MB ═══════════════════
  bool get isWithinSizeLimit =>
      fileSizeBytes <= 5 * 1024 * 1024;

  // ══ Regla de negocio: foto reciente ═════════════════
  bool get isFreshCapture {
    return DateTime.now()
            .difference(capturedAt)
            .inMinutes < 10;
  }

  @override
  List<Object?> get props => [
        localPath,
        fileSizeBytes,
        capturedAt,
        source,
        productId,
      ];
}