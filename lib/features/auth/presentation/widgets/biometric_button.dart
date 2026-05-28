import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../domain/repositories/auth_repository.dart';

class BiometricButton extends ConsumerWidget {
  const BiometricButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authRepository = sl<AuthRepository>();

    return IconButton(
      icon: const Icon(Icons.fingerprint, size: 48, color: Color(0xFF8B4513)),
      tooltip: 'Entrar con huella digital',
      onPressed: () async {
        // 1. Verificar disponibilidad
        final availableResult = await authRepository.isBiometricAvailable();

        availableResult.fold(
          (failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
          },
          (isAvailable) async {
            if (!isAvailable) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Biometría no disponible en este dispositivo'),
                ),
              );
              return;
            }

            // 2. Autenticar con huella
            final result = await authRepository.authenticateWithBiometrics(
              reason: 'Autenticarse para ingresar a Artesanías Andinas',
            );

            result.fold(
              (failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failure.message)),
                );
              },
              (success) {
                if (success) {
                  // 3. Marcar sesión biométrica activa → el router permite el acceso
                  ref.read(biometricSessionProvider.notifier).state = true;
                  // 4. Navegar a la tienda
                  context.go('/products');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Huella no reconocida. Intenta de nuevo.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
