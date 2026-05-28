// ============================================================================
//  features/favorites/presentation/pages/favorites_page.dart
//
//  LAB 13 — FavoritesPage v2
//  ✅ Usa favoritesCountProvider para el título
//  ✅ Eliminación optimista (ya implementada en FavoritesController)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/favorite_controller.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // PATRÓN 1: ref.watch()
    final favState = ref.watch(favoritesProvider);
    final favCount = ref.watch(favoritesCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          favCount > 0 ? 'Mis Favoritos ($favCount)' : 'Mis Favoritos',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/products'),
        ),
        actions: [
          if (favCount > 0)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Limpiar todos',
              onPressed: () => _confirmClearAll(context, ref),
            ),
        ],
      ),
      body: favState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $e'),
            ],
          ),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 72, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aún no tienes favoritos',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text('Toca ♥ en cualquier producto para guardarlo aquí'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (ctx, i) {
              final fav = favorites[i];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF8B4513),
                    child: Icon(Icons.shopping_bag, color: Colors.white),
                  ),
                  title: Text(fav.productName),
                  subtitle: Text(
                    'Agregado: ${fav.addedAt.day}/${fav.addedAt.month}/${fav.addedAt.year}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    // PATRÓN 3: ref.read() en callback
                    onPressed: () => ref
                        .read(favoritesProvider.notifier)
                        .removeFavorite(fav.productId),
                  ),
                  onTap: () => context.go('/products/${fav.productId}'),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmClearAll(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpiar favoritos'),
        content: const Text('¿Eliminar todos los favoritos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final favorites =
                  ref.read(favoritesProvider).valueOrNull ?? [];
              for (final fav in favorites) {
                await ref
                    .read(favoritesProvider.notifier)
                    .removeFavorite(fav.productId);
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
