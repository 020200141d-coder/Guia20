import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';

class ChatState {
  final List<ChatMessageEntity> messages;
  final bool isLoading;
  final String? error;
  final int totalTokens; // contador acumulado de tokens

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.totalTokens = 0,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isLoading,
    String? error,
    int? totalTokens,
  }) =>
      ChatState(
        messages: messages ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        totalTokens: totalTokens ?? this.totalTokens,
      );
}

class ChatNotifier extends StateNotifier<ChatState> {
  final SendMessageStreamingUseCase _sendStreaming;
  final GetChatHistoryUseCase _getHistory;
  final _uuid = const Uuid();

  ChatNotifier(this._sendStreaming, this._getHistory)
      : super(const ChatState());

  Future<void> loadHistory(String userId) async {
    state = state.copyWith(isLoading: true);
    final result = await _getHistory(userId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (msgs) => state = state.copyWith(messages: msgs, isLoading: false),
    );
  }

  Future<void> sendMessage({
    required String text,
    String? productContext,
  }) async {
    if (text.trim().isEmpty) return;

    // 1. Añadir mensaje del usuario
    final userMsg = ChatMessageEntity(
      id: _uuid.v4(),
      text: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
      productId: productContext,
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    // 2. Placeholder del modelo con streaming activo
    final modelMsgId = _uuid.v4();
    final streamingMsg = ChatMessageEntity(
      id: modelMsgId,
      text: '',
      role: MessageRole.model,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    state = state.copyWith(messages: [...state.messages, streamingMsg]);

    // 3. Consumir el stream de tokens
    final params = SendMessageParams(
      message: text.trim(),
      productContext: productContext,
    );

    String accumulated = '';
    try {
      await for (final chunk in _sendStreaming(params)) {
        chunk.fold(
          (f) {
            final updated = state.messages
                .map((m) => m.id == modelMsgId
                    ? m.copyWith(
                        text: 'Error: ${f.message}', isStreaming: false)
                    : m)
                .toList();
            state = state.copyWith(messages: updated, isLoading: false);
          },
          (token) {
            accumulated += token;
            final updated = state.messages
                .map((m) =>
                    m.id == modelMsgId ? m.copyWith(text: accumulated) : m)
                .toList();
            state = state.copyWith(messages: updated);
          },
        );
      }
    } catch (e) {
      // Error inesperado — mostrar en el mensaje del modelo
      final updated = state.messages
          .map((m) => m.id == modelMsgId
              ? m.copyWith(text: 'Error: $e', isStreaming: false)
              : m)
          .toList();
      state = state.copyWith(
        messages: updated,
        isLoading: false,
        error: 'Error al conectar con Gemini: $e',
      );
      return;
    }

    // 4. Finalizar streaming
    final finalMsgs = state.messages
        .map((m) =>
            m.id == modelMsgId ? m.copyWith(isStreaming: false) : m)
        .toList();
    // Estimación de tokens: ~4 chars por token (aproximación estándar)
    final estimatedTokens = (accumulated.length / 4).ceil();
    state = state.copyWith(
      messages: finalMsgs,
      isLoading: false,
      totalTokens: state.totalTokens + estimatedTokens,
    );
  }

  void clearError() => state = state.copyWith(error: null);

  void reset() {
    state = const ChatState();
    sl<AiChatRepository>().resetSession();
  }

  /// Exporta la conversación como texto plano
  String exportAsText() {
    final buffer = StringBuffer();
    buffer.writeln('=== Conversación con Tupac ===\n');
    for (final msg in state.messages) {
      final who = msg.role == MessageRole.user ? 'Tú' : 'Tupac';
      final time =
          '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}';
      buffer.writeln('[$time] $who: ${msg.text}\n');
    }
    return buffer.toString();
  }
}

final chatProvider =
    StateNotifierProvider.autoDispose<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(
    sl<SendMessageStreamingUseCase>(),
    sl<GetChatHistoryUseCase>(),
  ),
);
