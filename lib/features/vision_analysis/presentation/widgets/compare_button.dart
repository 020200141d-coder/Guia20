import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/vision_controller.dart';

class CompareButton extends ConsumerWidget {
  final List<String> imagePaths;
  final VoidCallback onCompare;

  const CompareButton({
    super.key,
    required this.imagePaths,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imagePaths.length < 2) return const SizedBox.shrink();

    return FilledButton.icon(
      onPressed: () {
        if (imagePaths.length >= 2) {
          onCompare();
        }
      },
      icon: const Icon(Icons.compare_arrows),
      label: const Text('Comparar artesanías'),
      style: FilledButton.styleFrom(backgroundColor: Colors.purple),
    );
  }
}