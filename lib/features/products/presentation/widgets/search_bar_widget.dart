// lib/features/products/presentation/widgets/search_bar_widget.dart
// LAB 13 — Búsqueda reactiva. ref.read() en onChanged (callback).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/product_controller.dart';

class SearchBarWidget extends ConsumerStatefulWidget {
  const SearchBarWidget({super.key});
  @override
  ConsumerState<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends ConsumerState<SearchBarWidget> {
  final _ctrl = TextEditingController();
  bool _active = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: _ctrl,
        onChanged: (q) {
          setState(() => _active = q.isNotEmpty);
          // ref.read() en callback → correcto
          ref.read(searchResultsProvider.notifier).search(q);
        },
        decoration: InputDecoration(
          hintText: 'Buscar artesanías, artesanos...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _active
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _ctrl.clear();
                    setState(() => _active = false);
                    ref.read(searchResultsProvider.notifier).clear();
                  })
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
      ),
    );
  }
}
