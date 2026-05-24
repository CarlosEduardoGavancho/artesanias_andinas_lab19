// ============================================================================
//  features/products/presentation/widgets/premium_toggle.dart
//
//  LAB 13 — Parte 6 (Tarea 4): Filtro Premium en tiempo real.
//  SwitchListTile con los patrones de ref correctos:
//    • ref.watch() para leer el estado (suscripción reactiva)
//    • ref.read() en onChanged (callback, sin suscripción)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/product_controller.dart';

class PremiumToggle extends ConsumerWidget {
  const PremiumToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch() — suscripción reactiva: reconstruye cuando cambia el bool
    final showPremium = ref.watch(showOnlyPremiumProvider);
    final count = ref.watch(filteredCountProvider);

    return SwitchListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      title: Row(
        children: [
          const Icon(Icons.workspace_premium, size: 18, color: Color(0xFFD4A017)),
          const SizedBox(width: 8),
          const Text('Solo Premium (> S/. 200)',
              style: TextStyle(fontSize: 13)),
          const Spacer(),
          if (showPremium)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF8B4513).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count producto${count == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8B4513),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      value: showPremium,
      // ref.read() en callback — correcto: no crea suscripción
      onChanged: (value) =>
          ref.read(showOnlyPremiumProvider.notifier).state = value,
      activeThumbColor: const Color(0xFF8B4513),
    );
  }
}
