import 'package:flutter/material.dart';

class ImageQuestionBar extends StatefulWidget {
  final bool isLoading;
  final void Function(String question) onAsk;

  const ImageQuestionBar({
    super.key,
    required this.isLoading,
    required this.onAsk,
  });

  @override
  State<ImageQuestionBar> createState() => _ImageQuestionBarState();
}

class _ImageQuestionBarState extends State<ImageQuestionBar> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  static const _suggestions = [
    '¿Cuánto podría costar esta pieza?',
    '¿Cómo se cuida esta artesanía?',
    '¿Es auténtica o industrial?',
    '¿Para qué ocasión es apropiada?',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) => ActionChip(
                label: Text(
                  _suggestions[i],
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: widget.isLoading
                    ? null
                    : () => widget.onAsk(_suggestions[i]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: InputDecoration(
                      hintText: 'Pregunta algo sobre esta artesanía...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    onSubmitted: (_) {
                      if (_ctrl.text.trim().isNotEmpty) {
                        widget.onAsk(_ctrl.text.trim());
                        _ctrl.clear();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: widget.isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.teal),
                  onPressed: widget.isLoading
                      ? null
                      : () {
                          if (_ctrl.text.trim().isNotEmpty) {
                            widget.onAsk(_ctrl.text.trim());
                            _ctrl.clear();
                          }
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}