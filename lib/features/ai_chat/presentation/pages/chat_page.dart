// ============================================================================
//  features/ai_chat/presentation/pages/chat_page.dart  (Lab 19 + Extensión)
//
//  Extensión — 3 mejoras:
//    1. Sugerencias iniciales: cuando el chat está vacío y hay producto en
//       contexto, _WelcomeWidget muestra 3 botones con preguntas predefinidas.
//       Al tocarlos, la pregunta se envía automáticamente vía sendMessage().
//    2. Contador de tokens: el AppBar muestra el total de tokens usados en
//       la sesión, leído de ChatState.totalTokens (proviene de usageMetadata).
//    3. Exportar conversación: botón en AppBar que genera texto plano con
//       todo el historial y lo comparte usando share_plus.
//
//  Otras características (Lab 19 base):
//    • Scroll automático con debounce (_scrollPending).
//    • Guard _historyRequested para evitar doble loadHistory.
//    • SnackBar con errores de historial.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../../../core/providers/firebase_providers.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String? productContext;
  final String? productName;

  const ChatPage({
    super.key,
    this.productContext,
    this.productName,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _scrollController = ScrollController();
  bool _scrollPending = false;
  bool _historyRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_historyRequested) return;
      _historyRequested = true;
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user != null) {
        ref.read(chatProvider.notifier).loadHistory(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollPending) return;
    _scrollPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollPending = false;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Tarea 3: Exportar conversación ────────────────────────────────────────
  void _exportConversation(List<ChatMessageEntity> messages) {
    if (messages.isEmpty) return;
    final buf = StringBuffer();
    buf.writeln('=== Conversación con Tupac — Asistente IA ===');
    final now = DateTime.now();
    buf.writeln(
        'Exportado el ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}');
    if (widget.productName != null) {
      buf.writeln('Producto: ${widget.productName}');
    }
    buf.writeln();

    for (final msg in messages) {
      final role = msg.role == MessageRole.user ? 'Usuario' : 'Tupac';
      final h = msg.timestamp.hour.toString().padLeft(2, '0');
      final m = msg.timestamp.minute.toString().padLeft(2, '0');
      buf.writeln('[$role] $h:$m');
      buf.writeln(msg.text);
      buf.writeln();
    }
    buf.writeln('=== Fin de la conversación ===');

    Share.share(
      buf.toString(),
      subject: 'Conversación con Tupac — Asistente IA',
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    ref.listen<ChatState>(chatProvider, (prev, next) {
      final countChanged =
          next.messages.length != (prev?.messages.length ?? 0);
      final lastTextChanged = next.isLoading &&
          next.messages.isNotEmpty &&
          (next.messages.last.text !=
              (prev?.messages.isNotEmpty == true
                  ? prev!.messages.last.text
                  : ''));
      if (countChanged || lastTextChanged) _scrollToBottom();

      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () => ref.read(chatProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tupac — Asistente IA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            // ── Tarea 2: segunda línea con producto + tokens ─────────────
            Text(
              _buildSubtitle(widget.productName, chatState.totalTokens),
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          // ── Tarea 3: Exportar conversación ───────────────────────────
          if (chatState.messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Exportar conversación',
              onPressed: () => _exportConversation(chatState.messages),
            ),
          // Reiniciar sesión
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Nueva conversación',
            onPressed: () => ref.read(chatProvider.notifier).reset(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.messages.isEmpty && !chatState.isLoading
                // ── Tarea 1: welcome con sugerencias ─────────────────────
                ? _WelcomeWidget(
                    productName: widget.productName,
                    hasProductContext: widget.productContext != null,
                    onSuggestionTap: (question) =>
                        ref.read(chatProvider.notifier).sendMessage(
                              text: question,
                              productContext: widget.productContext,
                            ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: chatState.messages.length,
                    itemBuilder: (_, i) =>
                        MessageBubble(message: chatState.messages[i]),
                  ),
          ),
          ChatInputBar(
            isLoading: chatState.isLoading,
            onSend: (text) =>
                ref.read(chatProvider.notifier).sendMessage(
                      text: text,
                      productContext: widget.productContext,
                    ),
          ),
        ],
      ),
    );
  }

  // ── Tarea 2: construir subtítulo del AppBar ────────────────────────────────
  static String _buildSubtitle(String? productName, int totalTokens) {
    final parts = <String>[];
    if (productName != null) parts.add(productName);
    if (totalTokens > 0) parts.add('$totalTokens tokens');
    return parts.isEmpty ? 'Especialista en artesanías andinas' : parts.join(' · ');
  }
}

// ── Tarea 1: Widget de bienvenida con sugerencias ─────────────────────────
class _WelcomeWidget extends StatelessWidget {
  final String? productName;
  final bool hasProductContext;
  final void Function(String question) onSuggestionTap;

  const _WelcomeWidget({
    required this.hasProductContext,
    required this.onSuggestionTap,
    this.productName,
  });

  // Preguntas predefinidas que aparecen cuando hay contexto de producto
  static const _suggestions = [
    '¿Qué técnica artesanal usa esta pieza?',
    '¿Cómo puedo cuidar esta artesanía?',
    '¿Hay piezas similares en el catálogo?',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            Text(
              productName != null
                  ? 'Pregúntame sobre $productName\no cualquier artesanía andina'
                  : 'Hola, soy Tupac 👋\n¿En qué puedo ayudarte hoy?',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),

            // ── Sugerencias (sólo si hay producto en contexto) ──────────
            if (hasProductContext) ...[
              const SizedBox(height: 28),
              const Text(
                'Preguntas sugeridas:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 12),
              ..._suggestions.map(
                (q) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => onSuggestionTap(q),
                      icon: const Icon(Icons.chat_bubble_outline, size: 16),
                      label: Text(
                        q,
                        textAlign: TextAlign.left,
                        style: const TextStyle(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
