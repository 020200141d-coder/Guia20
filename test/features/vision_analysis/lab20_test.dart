// Dart — test/features/vision_analysis/lab20_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'dart:typed_data';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import 'package:artesanias_andinas/core/errors/failures.dart';
import 'lab20_test.mocks.dart';

@GenerateMocks([ImageAnalysisRepository])
void main() {
  late MockImageAnalysisRepository mockRepo;
  late AnalyzeImageUseCase analyzeUseCase;
  late AskAboutImageUseCase askUseCase;

  final fakeImageBytes = Uint8List(100);
  final tAnalysis = CraftAnalysisEntity(
    id: "ana-001",
    imagePath: "/tmp/artesania.jpg",
    analysisText: "Textil andino con técnica Chinchero. Lana de alpaca.",
    mode: AnalysisMode.quick,
    analyzedAt: DateTime(2026, 5, 23),
  );

  setUp(() {
    mockRepo = MockImageAnalysisRepository();
    analyzeUseCase = AnalyzeImageUseCase(mockRepo);
    askUseCase = AskAboutImageUseCase(mockRepo);
  });

  group('CraftAnalysisEntity — reglas de negocio', () {
    test('isComplete: true cuando tiene texto y no está streaming', () {
      expect(tAnalysis.isComplete, isTrue);
    });

    test('isComplete: false durante streaming', () {
      final streaming = CraftAnalysisEntity(
        id: "s1",
        imagePath: "/tmp/a.jpg",
        analysisText: 'Textil...',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
        isStreaming: true,
      );
      expect(streaming.isComplete, isFalse);
    });

    test('hasImage: false cuando imagePath está vacío', () {
      final noImage = CraftAnalysisEntity(
        id: 'n1',
        imagePath: '',
        analysisText: '',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
      );
      expect(noImage.hasImage, isFalse);
    });

    test('copyWith actualiza texto manteniendo el modo', () {
      final updated = tAnalysis.copyWith(analysisText: 'Nuevo texto');
      expect(updated.analysisText, 'Nuevo texto');
      expect(updated.mode, AnalysisMode.quick);
    });
  });

  group('AnalyzeImageUseCase — análisis con modo predefinido', () {
    test('emite tokens al analizar en modo quick', () async {
      final tokens = ['Textil ', 'andino ', 'de Chinchero.'];
      when(mockRepo.analyzeImage(
        imageBytes: anyNamed('imageBytes'),
        mode: anyNamed('mode'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.fromIterable(
          tokens.map((t) => Right<Failure, String>(t))));
      
      final result = analyzeUseCase(AnalyzeImageParams(
        imageBytes: fakeImageBytes,
        mode: AnalysisMode.quick,
      ));
      final chunks = await result.toList();
      expect(chunks.length, 3);
    });

    test('emite Left(VisionAnalysisFailure) si Gemini falla', () async {
      when(mockRepo.analyzeImage(
        imageBytes: anyNamed('imageBytes'),
        mode: anyNamed('mode'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.value(const Left(
          VisionAnalysisFailure(message: 'API error'))));
      
      final result = analyzeUseCase(AnalyzeImageParams(
        imageBytes: fakeImageBytes,
        mode: AnalysisMode.detailed,
      ));
      final chunks = await result.toList();
      expect(chunks.first.isLeft(), isTrue);
    });
  });

  group('AskAboutImageUseCase — pregunta libre', () {
    test('emite tokens al responder pregunta libre', () async {
      when(mockRepo.askAboutImage(
        imageBytes: anyNamed('imageBytes'),
        question: anyNamed('question'),
      )).thenAnswer((_) => Stream.fromIterable([
            const Right("Su precio "),
            const Right("estimado es "),
            const Right("40-60 USD."),
          ]));
      
      final result = askUseCase(AskAboutImageParams(
        imageBytes: fakeImageBytes,
        question: '¿Cuánto cuesta esta pieza?',
      ));
      final chunks = await result.toList();
      expect(chunks.length, 3);
    });

    test('retorna failure si la imagen es inválida', () async {
      when(mockRepo.askAboutImage(
        imageBytes: anyNamed('imageBytes'),
        question: anyNamed('question'),
      )).thenAnswer((_) => Stream.value(const Left(
          VisionAnalysisFailure(message: 'Invalid image'))));
      
      final result = askUseCase(AskAboutImageParams(
        imageBytes: Uint8List(0),
        question: 'test',
      ));
      expect((await result.first).isLeft(), isTrue);
    });
  });

  group('Historial — getAnalysisHistory y saveAnalysis', () {
    test('retorna lista de análisis del historial', () async {
      when(mockRepo.getAnalysisHistory(any))
          .thenAnswer((_) async => Right([tAnalysis]));
      
      final result = await mockRepo.getAnalysisHistory('uid-123');
      expect(result.getOrElse(() => []).length, 1);
    });

    test('saveAnalysis retorna Right(unit) en éxito', () async {
      when(mockRepo.saveAnalysis(
        userId: anyNamed('userId'),
        analysis: anyNamed('analysis'),
      )).thenAnswer((_) async => const Right(unit));
      
      final result = await mockRepo.saveAnalysis(
        userId: 'uid-1',
        analysis: tAnalysis,
      );
      expect(result.isRight(), isTrue);
    });
  });
}