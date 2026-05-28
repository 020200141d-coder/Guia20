// ============================================================================
//  features/products/presentation/pages/product_list_page.dart
//
//  LAB 13 — ProductListPage v2
//  ─────────────────────────────────────────────────────────────────────────
//  PATRONES DE ref APLICADOS:
//  ✅ ref.watch()  — suscripción reactiva a providers
//  ✅ ref.listen() — efecto secundario (SnackBar de error) sin reconstruir
//  ✅ ref.read()   — en callbacks (onRetry, onRefresh) sin suscripción
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/product_controller.dart';
import '../../domain/entities/product_entity.dart';
import '../widgets/product_card.dart';

import '../../../../features/favorites/presentation/controllers/favorite_controller.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ── PATRÓN 1: ref.watch() — suscripción reactiva ─────────────────────
    final productsState = ref.watch(productListProvider);
    final filtered = ref.watch(filteredProductsProvider);
    final favCount = ref.watch(favoritesCountProvider);
    final isAuth = ref.watch(isAuthenticatedProvider);
    final showPremium = ref.watch(showOnlyPremiumProvider);
    final filteredCount = ref.watch(filteredCountProvider);

    // ── PATRÓN 2: ref.listen() — efecto secundario (NO reconstruye) ───────
    ref.listen<AsyncValue<List<ProductEntity>>>(
      productListProvider,
      (previous, next) {
        // Solo cuando APARECE un error (transición sin error → con error)
        if (next.hasError && !(previous?.hasError ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${next.error}'),
              backgroundColor: Colors.red.shade700,
              action: SnackBarAction(
                label: 'Reintentar',
                textColor: Colors.white,
                // ── PATRÓN 3: ref.read() en callback ──────────────────────
                onPressed: () =>
                    ref.read(productListProvider.notifier).refresh(),
              ),
            ),
          );
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Artesanías Andinas'),
        actions: [
          // Badge de favoritos
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () => context.go('/favorites'),
              ),
              if (favCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$favCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context, ref),
          ),
          
          IconButton(
            icon: const Icon(Icons.location_on),

            onPressed: () {

              context.push('/location');
            },
          ),
          // Logout si está autenticado
          if (isAuth)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Cerrar sesión',
              onPressed: () async {
                await ref.read(firebaseAuthControllerProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Barra de filtros
          

          // ⭐ ACTIVIDAD DE EXTENSIÓN — Toggle Premium
          _PremiumToggle(showPremium: showPremium, ref: ref),

          // Contador de resultados filtrados
          if (productsState.hasValue)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '$filteredCount producto${filteredCount != 1 ? 's' : ''}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),

          // Lista de productos
          Expanded(
            child: productsState.when(
              loading: () => const _SkeletonGrid(),
              error: (error, _) => _ErrorView(
                message: error.toString(),
                // PATRÓN 3: ref.read() en callback
                onRetry: () =>
                    ref.read(productListProvider.notifier).refresh(),
              ),
              data: (_) => filtered.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No se encontraron productos'),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      // PATRÓN 3: ref.read() en callback
                      onRefresh: () =>
                          ref.read(productListProvider.notifier).refresh(),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) => ProductCard(
                          product: filtered[i],
                          onTap: () =>
                              context.go('/products/${filtered[i].id}'),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSearch(BuildContext context, WidgetRef ref) {
    showSearch(
      context: context,
      delegate: _ProductSearchDelegate(ref),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// WIDGETS INTERNOS
// ─────────────────────────────────────────────────────────────────────────

/// ⭐ ACTIVIDAD DE EXTENSIÓN — Toggle para filtrar solo productos premium
class _PremiumToggle extends StatelessWidget {
  final bool showPremium;
  final WidgetRef ref;

  const _PremiumToggle({required this.showPremium, required this.ref});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: const Text(
        '✦ Solo Premium (precio > S/. 200)',
        style: TextStyle(fontSize: 13),
      ),
      value: showPremium,
      activeThumbColor: const Color(0xFFD4A017),
      // PATRÓN 3: ref.read() en onChanged (callback)
      onChanged: (val) =>
          ref.read(showOnlyPremiumProvider.notifier).state = val,
    );
  }
}

/// Skeleton loader — muestra mientras carga
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const _SkeletonCard(),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(color: Colors.grey.shade200),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 12,
                    width: 80,
                    color: Colors.grey.shade200,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vista de error con botón de reintento
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// SEARCH DELEGATE
// ─────────────────────────────────────────────────────────────────────────

class _ProductSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;
  _ProductSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        )
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, ''),
      );

  @override
  Widget buildResults(BuildContext context) => _SearchResults(
        query: query,
        onTap: (id) {
          close(context, '');
          context.go('/products/$id');
        },
      );

  @override
  Widget buildSuggestions(BuildContext context) => buildResults(context);
}

class _SearchResults extends ConsumerStatefulWidget {
  final String query;
  final void Function(int id) onTap;

  const _SearchResults({required this.query, required this.onTap});

  @override
  ConsumerState<_SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends ConsumerState<_SearchResults> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchResultsProvider.notifier).search(widget.query);
    });
  }

  @override
  void didUpdateWidget(_SearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      ref.read(searchResultsProvider.notifier).search(widget.query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (products) {
        if (widget.query.trim().isEmpty) {
          return const Center(child: Text('Escribe para buscar'));
        }
        if (products.isEmpty) {
          return const Center(child: Text('Sin resultados'));
        }
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (ctx, i) => ListTile(
            leading: const Icon(Icons.shopping_bag),
            title: Text(products[i].name),
            subtitle: Text(products[i].formattedPrice),
            onTap: () => widget.onTap(products[i].id),
          ),
        );
      },
    );
  }
}