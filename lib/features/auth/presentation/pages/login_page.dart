// lib/features/auth/presentation/pages/login_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/auth_controller.dart';
import '../widgets/biometric_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _loading = false;
  String? _errorMsg;

  Future<void> _signInWithGoogle() async {
    setState(() { _loading = true; _errorMsg = null; });
    final error = await ref.read(firebaseAuthControllerProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) { setState(() => _errorMsg = error); } else { context.go('/products'); }
  }

  Future<void> _signInWithApple() async {
    setState(() { _loading = true; _errorMsg = null; });
    final error = await ref.read(firebaseAuthControllerProvider.notifier).signInWithApple();
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) { setState(() => _errorMsg = error); } else { context.go('/products'); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 64),
              const Icon(Icons.shopping_bag_outlined, size: 80, color: Color(0xFF8B4513)),
              const SizedBox(height: 16),
              Text('Artesanias Andinas', textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold, color: const Color(0xFF8B4513))),
              const SizedBox(height: 8),
              Text('Cusco, Peru', textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
              const SizedBox(height: 64),
              if (_errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200)),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_errorMsg!, style: const TextStyle(color: Colors.red))),
                  ]),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _signInWithGoogle,
                  icon: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.g_mobiledata, size: 28),
                  label: const Text('Continuar con Google', style: TextStyle(fontSize: 16)),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                ),
              ),
              if (Platform.isIOS || Platform.isMacOS) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _signInWithApple,
                    icon: const Icon(Icons.apple, color: Colors.white),
                    label: const Text('Continuar con Apple', style: TextStyle(fontSize: 16, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const SizedBox(height: 20),
              const BiometricButton(),
              TextButton(onPressed: () => context.go('/products'), child: const Text('Explorar sin cuenta')),
              
            ],
          ),
        ),
      ),
    );
  }
}