// lib/core/router/app_router.dart
// Lab 15 + Lab 17: Auth + GPS Tracking

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';

import '../../features/favorites/presentation/pages/favorites_page.dart';

import '../../features/auth/presentation/pages/login_page.dart';

import '../../features/location/presentation/pages/location_page.dart';

//  AGREGADO (CAMERA)
import '../../features/camera/presentation/pages/camera_page.dart';

// AI CHAT — Lab 19
import '../../features/ai_chat/presentation/pages/chat_page.dart';

// VISION ANALYSIS — Lab 20
import '../../features/vision_analysis/presentation/pages/vision_analysis_page.dart';

import '../providers/firebase_providers.dart';

final navigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter(
  ProviderContainer container,
) {

  return GoRouter(

    navigatorKey: navigatorKey,

    initialLocation: '/login',

    refreshListenable:
        _AuthChangeNotifier(container),

    redirect: (context, state) {

      final authAsync =
          container.read(authStateProvider);

      final isLoading =
          authAsync.isLoading;

      final isAuth =
          container.read(
            isAuthenticatedProvider,
          );

      final isLogin =
          state.matchedLocation == '/login';

      if (isLoading) return null;

      if (!isAuth && !isLogin) {
        return '/login';
      }

      if (isAuth && isLogin) {
        return '/products';
      }

      return null;
    },

    routes: [

      /// =====================================================
      /// LOGIN
      /// =====================================================
      GoRoute(
        path: '/login',
        name: 'login',

        builder: (context, state) =>
            const LoginPage(),
      ),

      /// =====================================================
      /// PRODUCTOS
      /// =====================================================
      GoRoute(
        path: '/products',
        name: 'products',

        builder: (context, state) =>
            const ProductListPage(),

        routes: [

          GoRoute(
            path: ':id',
            name: 'product-detail',

            builder: (context, state) {

              final id = int.parse(
                state.pathParameters['id'] ?? '0',
              );

              return ProductDetailPage(
                productId: id,
              );
            },
          ),
        ],
      ),

      /// =====================================================
      /// FAVORITOS
      /// =====================================================
      GoRoute(
        path: '/favorites',
        name: 'favorites',

        builder: (context, state) =>
            const FavoritesPage(),
      ),

      /// =====================================================
      /// GPS TRACKING
      /// =====================================================
      GoRoute(
        path: '/location',
        name: 'location',

        builder: (context, state) =>
            const LocationPage(),
      ),

      /// =====================================================
      /// CAMERA
      /// =====================================================
      GoRoute(
        path: '/camera',
        name: 'camera',

        builder: (context, state) =>
            const CameraPage(),
      ),

      /// =====================================================
      /// AI CHAT — Lab 19
      /// =====================================================
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) {
          final extra = state.extra as Map<String, String?>?;
          return ChatPage(
            productContext: extra?['productContext'],
            productName: extra?['productName'],
          );
        },
      ),

      /// =====================================================
      /// VISION ANALYSIS — Lab 20
      /// =====================================================
      GoRoute(
        path: '/vision',
        name: 'vision',
        builder: (context, state) {
          final extra = state.extra as Map<String, String?>;
          return VisionAnalysisPage(
            imagePath: extra['imagePath']!,
            productContext: extra['productContext'],
          );
        },
      ),
    ],

    /// =====================================================
    /// ERROR PAGE
    /// =====================================================
    errorBuilder: (context, state) {

      return Scaffold(

        appBar: AppBar(
          title: const Text(
            'Página no encontrada',
          ),
        ),

        body: Center(
          child: Text(
            'Ruta no encontrada: ${state.uri}',
          ),
        ),
      );
    },
  );
}

/// ===========================================================
/// Convierte Stream Firebase → Listenable
/// ===========================================================
class _AuthChangeNotifier extends ChangeNotifier {

  _AuthChangeNotifier(
    ProviderContainer container,
  ) {

    container.listen(
      authStateProvider,
      (_, __) => notifyListeners(),
    );

    // También escuchar cambios de sesión biométrica
    container.listen(
      biometricSessionProvider,
      (_, __) => notifyListeners(),
    );
  }
}