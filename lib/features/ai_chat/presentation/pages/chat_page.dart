import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../../../../core/providers/firebase_providers.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String? productContext;
  final String? productName;

  const ChatPage({super.key, this.productContext, this.productName});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user != null) {
        ref.read(chatProvider.notifier).loadHistory(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendSuggestion(String text) {
    ref.read(chatProvider.notifier).sendMessage(
          text: text,
          productContext: widget.productContext,
        );
  }

  void _exportConversation() {
    final text = ref.read(chatProvider.notifier).exportAsText();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Conversación copiada al portapapeles'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    ref.listen<ChatState>(chatProvider, (prev, next) {
      if (next.messages.length != (prev?.messages.length ?? 0)) {
        _scrollToBottom();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () => ref.read(chatProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tupac — Asistente IA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (widget.productName != null)
              Text(
                widget.productName!,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          // Contador de tokens estimados
          if (chatState.totalTokens > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Text(
                  '~${chatState.totalTokens} tokens',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ),
            ),
          // Exportar conversación
          if (chatState.messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Copiar conversación',
              onPressed: _exportConversation,
            ),
          // Nueva conversación
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Nueva conversación',
            onPressed: () => ref.read(chatProvider.notifier).reset(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.messages.isEmpty && !chatState.isLoading
                ? _WelcomeWidget(
                    productName: widget.productName,
                    onSuggestionTap: _sendSuggestion,
                    productContext: widget.productContext,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: chatState.messages.length,
                    itemBuilder: (_, i) =>
                        MessageBubble(message: chatState.messages[i]),
                  ),
          ),
          ChatInputBar(
            isLoading: chatState.isLoading,
            onSend: (text) => ref.read(chatProvider.notifier).sendMessage(
                  text: text,
                  productContext: widget.productContext,
                ),
          ),
        ],
      ),
    );
  }
}

// ── Widget de bienvenida con sugerencias de preguntas ─────────────────────
class _WelcomeWidget extends StatelessWidget {
  final String? productName;
  final String? productContext;
  final void Function(String) onSuggestionTap;

  const _WelcomeWidget({
    this.productName,
    this.productContext,
    required this.onSuggestionTap,
  });

  List<_Suggestion> get _suggestions {
    if (productName != null) {
      return [
        _Suggestion(
          icon: Icons.build_outlined,
          label: '¿Qué técnica se usa?',
          question: '¿Qué técnica artesanal se usa para hacer "$productName"?',
        ),
        _Suggestion(
          icon: Icons.favorite_border,
          label: '¿Cómo cuidarlo?',
          question: '¿Cómo debo cuidar y limpiar "$productName"?',
        ),
        _Suggestion(
          icon: Icons.compare_arrows,
          label: 'Piezas similares',
          question:
              '¿Qué otras artesanías andinas son similares a "$productName"?',
        ),
      ];
    }
    return [
      _Suggestion(
        icon: Icons.star_border,
        label: 'Artesanías populares',
        question: '¿Cuáles son las artesanías andinas más populares del Cusco?',
      ),
      _Suggestion(
        icon: Icons.card_giftcard,
        label: 'Idea de regalo',
        question:
            'Necesito un regalo artesanal para alguien especial, ¿qué me recomiendas?',
      ),
      _Suggestion(
        icon: Icons.history_edu,
        label: 'Historia y cultura',
        question:
            '¿Cuál es el significado cultural de los textiles andinos del Cusco?',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              Text(
                productName != null
                    ? 'Pregúntame sobre $productName\no cualquier artesanía andina'
                    : 'Hola, soy Tupac\n¿En qué puedo ayudarte hoy?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              // Sugerencias de preguntas
              ..._suggestions.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton.icon(
                    onPressed: () => onSuggestionTap(s.question),
                    icon: Icon(s.icon, size: 18),
                    label: Text(s.label),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Suggestion {
  final IconData icon;
  final String label;
  final String question;
  const _Suggestion(
      {required this.icon, required this.label, required this.question});
}
