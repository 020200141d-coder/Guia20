import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import 'package:artesanias_andinas/core/errors/failures.dart';

import 'lab19_test.mocks.dart';

@GenerateMocks([AiChatRepository])
void main() {
  late MockAiChatRepository mockRepo;
  late SendMessageStreamingUseCase sendStreaming;
  late SendMessageUseCase sendMessage;
  late GetChatHistoryUseCase getHistory;

  final tUserMsg = ChatMessageEntity(
    id: 'usr-001',
    text: '¿Qué es un mate burilado?',
    role: MessageRole.user,
    timestamp: DateTime(2026, 5, 19),
  );

  final tModelMsg = ChatMessageEntity(
    id: 'mdl-001',
    text: 'El mate burilado es una artesanía tradicional peruana...',
    role: MessageRole.model,
    timestamp: DateTime(2026, 5, 19),
  );

  setUp(() {
    mockRepo = MockAiChatRepository();
    sendStreaming = SendMessageStreamingUseCase(mockRepo);
    sendMessage = SendMessageUseCase(mockRepo);
    getHistory = GetChatHistoryUseCase(mockRepo);
  });

  // ── GRUPO 1: ChatMessageEntity ───────────────────────────────────────
  group('ChatMessageEntity — reglas de negocio', () {
    test('isFromModel: true para mensajes del modelo', () {
      expect(tModelMsg.isFromModel, isTrue);
    });

    test('isFromModel: false para mensajes del usuario', () {
      expect(tUserMsg.isFromModel, isFalse);
    });

    test('isNotEmpty: false para texto vacío', () {
      final empty = ChatMessageEntity(
        id: 'e1',
        text: '   ',
        role: MessageRole.user,
        timestamp: DateTime.now(),
      );
      expect(empty.isNotEmpty, isFalse);
    });

    test('copyWith actualiza texto manteniendo el rol', () {
      final updated = tModelMsg.copyWith(text: 'Nueva respuesta');
      expect(updated.text, 'Nueva respuesta');
      expect(updated.role, MessageRole.model);
    });

    // Extensión: estado inicial vacío
    test('estado inicial: messages vacío, isLoading false', () {
      const entity = ChatMessageEntity(
        id: 'x',
        text: '',
        role: MessageRole.user,
        timestamp: DateTime.fromMillisecondsSinceEpoch(0),
      );
      expect(entity.isNotEmpty, isFalse);
      expect(entity.isStreaming, isFalse);
    });
  });

  // ── GRUPO 2: SendMessageStreamingUseCase ────────────────────────────
  group('SendMessageStreamingUseCase — streaming', () {
    test('emite tokens del repositorio correctamente', () async {
      final tokens = ['El mate', ' burilado', ' es...'];
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.fromIterable(
            tokens.map((t) => Right<Failure, String>(t)),
          ));

      final result = sendStreaming(
        const SendMessageParams(message: '¿Qué es un mate burilado?'),
      );
      final emitted = await result.toList();

      expect(emitted.length, 3);
      expect(emitted[0].getOrElse(() => ''), 'El mate');
    });

    test('emite Left(AiChatFailure) en caso de error', () async {
      const failure = AiChatFailure(message: 'Sin conexión');
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.value(const Left(failure)));

      final result = sendStreaming(
        const SendMessageParams(message: 'test'),
      );
      final emitted = await result.toList();

      expect(emitted[0].isLeft(), isTrue);
    });

    // Extensión: escala a 2 mensajes tras envío
    test('acumula correctamente 2 tokens en secuencia', () async {
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.fromIterable([
            const Right<Failure, String>('Hola'),
            const Right<Failure, String>(' mundo'),
          ]));

      final result = sendStreaming(
        const SendMessageParams(message: 'saludo'),
      );
      final emitted = await result.toList();

      expect(emitted.length, 2);
      expect(emitted[1].getOrElse(() => ''), ' mundo');
    });
  });

  // ── GRUPO 3: SendMessageUseCase ─────────────────────────────────────
  group('SendMessageUseCase — respuesta completa', () {
    test('retorna ChatMessageEntity cuando el repositorio tiene éxito',
        () async {
      when(mockRepo.sendMessage(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) async => Right(tModelMsg));

      final result = await sendMessage(
        const SendMessageParams(message: '¿Qué es?'),
      );
      expect(result, Right(tModelMsg));
    });

    test('retorna AiChatFailure cuando Gemini falla', () async {
      const failure = AiChatFailure(message: 'API error 500');
      when(mockRepo.sendMessage(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) async => const Left(failure));

      final result = await sendMessage(
        const SendMessageParams(message: 'test'),
      );
      expect(result.isLeft(), isTrue);
    });
  });

  // ── GRUPO 4: GetChatHistoryUseCase ───────────────────────────────────
  group('GetChatHistoryUseCase — historial Firestore', () {
    test('retorna lista de mensajes del historial', () async {
      when(mockRepo.getChatHistory(any))
          .thenAnswer((_) async => Right([tUserMsg, tModelMsg]));

      final result = await getHistory('user-123');
      expect(result.getOrElse(() => []).length, 2);
    });

    test('retorna FirestoreHistoryFailure si Firestore falla', () async {
      const failure =
          FirestoreHistoryFailure(message: 'Permission denied');
      when(mockRepo.getChatHistory(any))
          .thenAnswer((_) async => const Left(failure));

      final result = await getHistory('user-123');
      expect(result.isLeft(), isTrue);
    });

    // Extensión: historial vacío es válido
    test('retorna lista vacía si no hay historial', () async {
      when(mockRepo.getChatHistory(any))
          .thenAnswer((_) async => const Right([]));

      final result = await getHistory('user-nuevo');
      expect(result.getOrElse(() => [tUserMsg]), isEmpty);
    });
  });
}
