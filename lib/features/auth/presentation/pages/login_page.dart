// ============================================================================
//  features/auth/presentation/pages/login_page.dart  (Lab 15 — Firebase)
//
//  Login social con Google y Apple Sign-In.
//  El guard reactivo del GoRouter navega automáticamente a /products
//  cuando authStateProvider emite un usuario no nulo.
// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_controller.dart';
import '../widgets/biometric_button.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    // Mientras Firebase verifica la sesión persistida, mostrar spinner.
    // Esto evita el flash del formulario de login al reabrir la app con sesión activa.
    final authStreamState = ref.watch(authStateProvider);
    if (authStreamState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 64),

              // Logo / Header
              const Icon(Icons.shopping_bag_outlined,
                  size: 80, color: Color(0xFF8B4513)),
              const SizedBox(height: 20),
              Text(
                'Artesanías Andinas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B4513),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Cusco, Perú',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const Text(
                'Inicia sesión para acceder a tu cuenta',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 56),

              // Mostrar error si existe
              if (authState.hasError)
                _ErrorBanner(message: authState.error.toString()),

              // Botón Google
              _SocialButton(
                onPressed: isLoading
                    ? null
                    : () => _signInWithGoogle(context, ref),
                icon: _GoogleIcon(),
                label: 'Continuar con Google',
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                borderColor: Colors.grey.shade300,
              ),

              const SizedBox(height: 16),

              // Botón Apple — solo iOS / macOS
              if (!kIsWeb &&
                  (defaultTargetPlatform == TargetPlatform.iOS ||
                      defaultTargetPlatform == TargetPlatform.macOS))
                _SocialButton(
                  onPressed: isLoading
                      ? null
                      : () => _signInWithApple(context, ref),
                  icon: const Icon(Icons.apple, color: Colors.white, size: 22),
                  label: 'Continuar con Apple',
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),

              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),

              const SizedBox(height: 16),

              // Botón de biometría (se oculta si no hay biometría disponible)
              BiometricButton(
                onSuccess: () {
                  // La sesión Firebase ya existe (persistida del login anterior).
                  // Solo necesitamos navegar al catálogo.
                  context.go('/products');
                },
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Acceso de invitado
              OutlinedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => _goToProducts(context),
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Explorar sin cuenta'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),

              const SizedBox(height: 40),

              // Información de seguridad
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, size: 16, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tu sesión se mantiene activa de forma segura con Firebase',
                        style: TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle(BuildContext context, WidgetRef ref) async {
    final error = await ref.read(authProvider.notifier).signInWithGoogle();
    if (!context.mounted) return;
    if (error != null) {
      _showError(context, error);
    } else {
      // Navegación manual como respaldo; el guard reactivo también lo hace,
      // pero puede llegar con un frame de retraso.
      context.go('/products');
    }
  }

  Future<void> _signInWithApple(BuildContext context, WidgetRef ref) async {
    final error = await ref.read(authProvider.notifier).signInWithApple();
    if (!context.mounted) return;
    if (error != null) {
      _showError(context, error);
    } else {
      context.go('/products');
    }
  }

  void _goToProducts(BuildContext context) {
    context.go('/products');
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  const _SocialButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: Text(label, style: const TextStyle(fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: borderColor != null
              ? BorderSide(color: borderColor!)
              : BorderSide.none,
          elevation: 1,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: const Text(
        'G',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF4285F4),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
