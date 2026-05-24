// ============================================================================
//  features/auth/presentation/widgets/biometric_button.dart  (Lab 18)
//
//  Widget autocontenido que muestra el botón de biometría.
//  Se oculta automáticamente si el dispositivo no tiene biometría disponible.
//  Adapta el ícono según el hardware: huella o Face ID.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../controllers/biometric_controller.dart';

class BiometricButton extends ConsumerWidget {
  final VoidCallback onSuccess;
  const BiometricButton({super.key, required this.onSuccess});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bioState = ref.watch(biometricProvider);

    // Escuchar éxito para navegar, y fallos para mostrar SnackBar
    ref.listen<BiometricState>(biometricProvider, (_, next) {
      if (next.status == BiometricStatus.success) onSuccess();
      if (next.status == BiometricStatus.failed &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.errorMessage!),
          backgroundColor: Colors.orange,
        ));
      }
    });

    // No mostrar si la biometría no está disponible
    if (bioState.status == BiometricStatus.unavailable) {
      return const SizedBox.shrink();
    }

    // Determinar el ícono según el tipo de biometría disponible
    final hasFace =
        bioState.availableTypes.contains(BiometricType.face);
    final icon = hasFace ? Icons.face : Icons.fingerprint;
    final label =
        hasFace ? 'Iniciar con Face ID' : 'Iniciar con huella';

    return Column(
      children: [
        const Divider(),
        const Text('o', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: bioState.status == BiometricStatus.authenticating
              ? null
              : () => ref.read(biometricProvider.notifier).authenticate(),
          icon: bioState.status == BiometricStatus.authenticating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(icon),
          label: Text(label),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48)),
        ),
      ],
    );
  }
}
