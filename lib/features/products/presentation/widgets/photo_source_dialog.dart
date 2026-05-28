// lib/features/products/presentation/widgets/photo_source_dialog.dart

import 'package:flutter/material.dart';

class PhotoSourceDialog extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const PhotoSourceDialog({
    super.key,
    required this.onCamera,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.add_a_photo, color: Colors.orange),
          ),
          const SizedBox(width: 12),
          const Text(
            'Añadir foto',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: const Text(
        '¿Cómo quieres obtener la foto de tu artesanía?',
        style: TextStyle(fontSize: 14),
      ),
      actions: [
        // Botón Cancelar
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
        ),
        const SizedBox(height: 8),
        // Botón Galería
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            onGallery();
          },
          icon: const Icon(Icons.photo_library),
          label: const Text('Galería'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        const SizedBox(width: 8),
        // Botón Cámara
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            onCamera();
          },
          icon: const Icon(Icons.camera_alt),
          label: const Text('Cámara'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
      actionsPadding: const EdgeInsets.all(16),
      actionsAlignment: MainAxisAlignment.center,
    );
  }
}