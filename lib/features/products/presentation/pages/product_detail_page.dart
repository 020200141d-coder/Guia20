// ============================================================================
//  features/products/presentation/pages/product_detail_page.dart
// ============================================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../../../favorites/presentation/controllers/favorite_controller.dart';
import '../../../camera/domain/entities/captured_photo_entity.dart';

// Provider que persiste la foto local por productId durante toda la sesión
// keepAlive: true evita que se destruya al salir de la pantalla
final productLocalPhotoProvider =
    StateProvider.family<String?, int>((ref, productId) {
  ref.keepAlive();
  return null;
});

class ProductDetailPage extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productDetailProvider(widget.productId));
    final favoritesState = ref.watch(favoritesProvider);
    // Foto local persistida en el provider (sobrevive navegación)
    final localPhotoPath =
        ref.watch(productLocalPhotoProvider(widget.productId));

    return Scaffold(
      body: productState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (product) {
          final isFavorite = favoritesState.valueOrNull
                  ?.any((f) => f.productId == product.id) ??
              false;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    product.name,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Si hay foto local la muestra, si no usa la de red
                  background: localPhotoPath != null
                      ? Image.file(
                          File(localPhotoPath),
                          fit: BoxFit.cover,
                        )
                      : _buildImage(product.imageUrl),
                ),
                actions: [
                  // BOTÓN DE CÁMARA
                  IconButton(
                    icon: const Icon(Icons.add_a_photo),
                    onPressed: () async {
                      final photo =
                          await context.push<CapturedPhotoEntity>('/camera');
                      if (photo != null && mounted) {
                        // Guardar en provider — persiste al volver a la pantalla
                        ref
                            .read(productLocalPhotoProvider(widget.productId)
                                .notifier)
                            .state = photo.localPath;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Foto actualizada correctamente'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    tooltip: 'Añadir foto',
                  ),
                  // BOTÓN DE FAVORITOS
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                    onPressed: () => _toggleFavorite(product, isFavorite),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product.formattedPrice,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF8B4513),
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Chip(
                            label: Text(product.stockStatus),
                            backgroundColor: product.isAvailable
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(label: Text(product.category.label)),
                          if (product.isPremium)
                            const Chip(
                              label: Text('✦ Premium'),
                              backgroundColor: Color(0xFFFFF9C4),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _InfoRow(
                          icon: Icons.person,
                          label: 'Artesano',
                          value: product.artisan),
                      _InfoRow(
                          icon: Icons.location_on,
                          label: 'Origen',
                          value: product.origin),
                      const Divider(height: 32),
                      Text(
                        'Descripción',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: product.isAvailable ? () {} : null,
                          icon: const Icon(Icons.shopping_cart),
                          label: Text(product.isAvailable
                              ? 'Agregar al carrito'
                              : 'Sin stock'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 80), // espacio para el FAB
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: productState.valueOrNull == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(
                '/chat',
                extra: {
                  'productContext':
                      '${productState.valueOrNull!.name}: ${productState.valueOrNull!.description}',
                  'productName': productState.valueOrNull!.name,
                },
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Preguntar a Tupac'),
              backgroundColor: Colors.blue,
            ),
    );
  }

  Widget _buildImage(String url) {
    if (url.isEmpty) {
      return Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.image, size: 64, color: Colors.brown),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.broken_image, size: 64),
      ),
    );
  }

  void _toggleFavorite(ProductEntity product, bool isFavorite) {
    final controller = ref.read(favoritesProvider.notifier);
    if (isFavorite) {
      controller.removeFavorite(product.id);
    } else {
      controller.addFavorite(product);
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.brown),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
