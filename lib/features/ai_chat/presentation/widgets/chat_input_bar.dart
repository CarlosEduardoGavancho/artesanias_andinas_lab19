// ============================================================================
//  features/ai_chat/presentation/widgets/chat_input_bar.dart  (Lab 19)
//
//  Barra de entrada de texto multi-línea con:
//    • AnimatedSwitcher entre botón de envío y CircularProgressIndicator.
//    • Botón de envío activo solo cuando hay texto y no hay carga.
//    • TextField deshabilitado durante la carga (bloquea envío por teclado).
//    • _isSending: flag local que bloquea el botón en el mismo frame del tap,
//      antes de que el isLoading del padre llegue al próximo rebuild.
//      Se resetea en didUpdateWidget cuando isLoading vuelve a false.
//    • Soporte para envío con tecla Enter en teclados físicos.
// ============================================================================

import 'package:flutter/material.dart';

class ChatInputBar extends StatefulWidget {
  final bool isLoading;
  final void Function(String text) onSend;

  const ChatInputBar({
    super.key,
    required this.isLoading,
    required this.onSend,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  /// Flag de debounce local.
  /// Se activa en el mismo frame del tap (antes de que isLoading se propague
  /// desde el padre) para bloquear dobles clics rápidos.
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(
      () => setState(() => _hasText = _ctrl.text.trim().isNotEmpty),
    );
  }

  @override
  void didUpdateWidget(ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cuando el padre termina la carga, resetear el flag local.
    if (oldWidget.isLoading && !widget.isLoading && _isSending) {
      setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    // Guard compuesto: texto vacío, carga en progreso, o doble-tap local
    if (_ctrl.text.trim().isEmpty || widget.isLoading || _isSending) return;

    // Activar flag inmediatamente (mismo frame, antes del próximo rebuild)
    setState(() => _isSending = true);

    final text = _ctrl.text.trim();
    _ctrl.clear();
    widget.onSend(text);
    // _isSending se resetea en didUpdateWidget cuando isLoading vuelve a false
  }

  bool get _canSend => _hasText && !widget.isLoading && !_isSending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              maxLines: null,
              // Deshabilitar el campo durante la carga bloquea también
              // el envío por teclado físico (Enter / enviar del teclado virtual)
              enabled: !widget.isLoading && !_isSending,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: widget.isLoading
                    ? 'Tupac está respondiendo…'
                    : '¿Qué quieres saber sobre esta artesanía?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          // Botón de enviar / indicador de carga
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: (widget.isLoading || _isSending)
                ? const SizedBox(
                    key: ValueKey('loading'),
                    width: 40,
                    height: 40,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    key: const ValueKey('send'),
                    onPressed: _canSend ? _send : null,
                    icon: const Icon(Icons.send_rounded),
                    color: Colors.blue,
                    iconSize: 28,
                  ),
          ),
        ],
      ),
    );
  }
}
