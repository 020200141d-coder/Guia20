import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PublishButton extends StatelessWidget {
  final String imagePath;
  final String aiDescription;
  final String userId;
  final VoidCallback onSuccess;

  const PublishButton({
    super.key,
    required this.imagePath,
    required this.aiDescription,
    required this.userId,
    required this.onSuccess,
  });

  Future<void> _publish(BuildContext context) async {
    try {
      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      // 1. Subir foto a Firebase Storage
      final file = File(imagePath);
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('products/$userId/$fileName.jpg');
      await storageRef.putFile(file);
      final photoUrl = await storageRef.getDownloadURL();

      // 2. Crear documento del producto en Firestore
      await FirebaseFirestore.instance.collection('products').add({
        'name': 'Producto artesanal',
        'description': aiDescription,
        'photoUrl': photoUrl,
        'artisanId': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'aiGenerated': true,
      });

      // Cerrar diálogo de carga
      if (context.mounted) Navigator.pop(context);

      // 3. Mostrar éxito
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Producto publicado con éxito'),
            backgroundColor: Colors.green,
          ),
        );
        onSuccess();
      }
    } catch (e) {
      // Cerrar diálogo de carga si está abierto
      if (context.mounted) Navigator.pop(context);
      
      // Mostrar error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al publicar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _publish(context),
      icon: const Icon(Icons.publish),
      label: const Text('Publicar producto'),
      style: FilledButton.styleFrom(backgroundColor: Colors.green),
    );
  }
}