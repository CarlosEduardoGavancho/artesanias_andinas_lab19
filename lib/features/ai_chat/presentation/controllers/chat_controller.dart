// ============================================================================
//  features/ai_chat/presentation/controllers/chat_controller.dart  (Lab 19)
//
//  ChatNotifier gestiona la lista de mensajes, el estado de carga y el
//  proceso de streaming.
//
//  Patrón clave — "mensaje fantasma":
//    1. Se añade un mensaje vacío con isStreaming:true al iniciar el stream.
//    2. Cada token se concatena en ese mismo mensaje (sin crear uno nuevo).
//    3. Al finalizar, isStreaming pasa a false.
//
//  Extensión:
//    • totalTokens en ChatState — se actualiza después de cada respuesta
//      leyendo AiChatRepository.getSessionTokens().
//    • AiChatRepository inyectado directamente para resetSession() y
//      getSessionTokens() sin usar sl<> (facilita tests unitarios puros).
//    • _rateLimitCooldownUntil — cooldown de 30 s tras error 429.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';

// ── Estado del chat ────────────────────────────────────────────────────────
class ChatState {
  final List<ChatMessageEntity> messages;
  final bool isLoading;
  final String? error;
  final int totalTokens;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.totalTokens = 0,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isLoading,
    String? error,
    int? totalTokens,
  }) =>
      ChatState(
        messages: messages ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        totalTokens: totalTokens ?? this.totalTokens,
      );
}

// ── Notifier ───────────────────────────────────────────────────────────────
class ChatNotifier extends StateNotifier<ChatState> {
  final SendMessageStreamingUseCase _sendStreaming;
  final GetChatHistoryUseCase _getHistory;
  final AiChatRepository _repository;
  final _uuid = const Uuid();

  bool _historyLoaded = false;
  DateTime? _rateLimitCooldownUntil;

  ChatNotifier(this._sendStreaming, this._getHistory, this._repository)
      : super(const ChatState());

  // ── Cargar historial desde Firestore (sólo la primera vez) ────────────────
  Future<void> loadHistory(String userId) async {
    if (_historyLoaded || state.isLoading) return;
    _historyLoaded = true;

    state = state.copyWith(isLoading: true);
    final result = await _getHistory(userId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (msgs) => state = state.copyWith(messages: msgs, isLoading: false),
    );
  }

  // ── Enviar mensaje con streaming ───────────────────────────────────────────
  Future<void> sendMessage({
    required String text,
    String? productContext,
  }) async {
    if (state.isLoading || text.trim().isEmpty) return;

    // ── Cooldown de rate-limit (30 s tras un error 429) ─────────────────
    if (_rateLimitCooldownUntil != null &&
        DateTime.now().isBefore(_rateLimitCooldownUntil!)) {
      final secs =
          _rateLimitCooldownUntil!.difference(DateTime.now()).inSeconds + 1;
      final userMsg = ChatMessageEntity(
        id: _uuid.v4(),
        text: text.trim(),
        role: MessageRole.user,
        timestamp: DateTime.now(),
        productId: productContext,
      );
      final cooldownMsg = ChatMessageEntity(
        id: _uuid.v4(),
        text:
            'Asistente ocupado. Espera $secs segundo${secs == 1 ? '' : 's'} antes de volver a preguntar.',
        role: MessageRole.model,
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, userMsg, cooldownMsg],
      );
      return;
    }

    // 1. Mensaje del usuario
    final userMsg = ChatMessageEntity(
      id: _uuid.v4(),
      text: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
      productId: productContext,
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    // 2. Ghost message vacío del modelo
    final modelMsgId = _uuid.v4();
    final streamingMsg = ChatMessageEntity(
      id: modelMsgId,
      text: '',
      role: MessageRole.model,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    state = state.copyWith(
      messages: [...state.messages, streamingMsg],
    );

    // 3. Consumir el stream de tokens
    final params = SendMessageParams(
      message: text.trim(),
      productContext: productContext,
    );

    String accumulated = '';
    bool errorHandled = false;

    try {
      await for (final chunk in _sendStreaming(params)) {
        chunk.fold(
          (f) {
            final cleanMsg =
                f.message.replaceFirst(RegExp(r'^Exception:\s*'), '');
            if (_isRateLimitMessage(cleanMsg)) {
              _rateLimitCooldownUntil =
                  DateTime.now().add(const Duration(seconds: 30));
            }
            final updatedMsgs = state.messages
                .map((m) => m.id == modelMsgId
                    ? m.copyWith(text: cleanMsg, isStreaming: false)
                    : m)
                .toList();
            state = state.copyWith(messages: updatedMsgs, isLoading: false);
            errorHandled = true;
          },
          (token) {
            accumulated += token;
            final updatedMsgs = state.messages
                .map((m) => m.id == modelMsgId
                    ? m.copyWith(text: accumulated)
                    : m)
                .toList();
            state = state.copyWith(messages: updatedMsgs);
          },
        );
        if (errorHandled) break;
      }
    } catch (e) {
      final errorText = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      if (_isRateLimitMessage(errorText)) {
        _rateLimitCooldownUntil =
            DateTime.now().add(const Duration(seconds: 30));
      }
      final errMsgs = state.messages
          .map((m) => m.id == modelMsgId
              ? m.copyWith(text: errorText, isStreaming: false)
              : m)
          .toList();
      state = state.copyWith(messages: errMsgs, isLoading: false);
      return;
    }

    // 4. Finalizar streaming y actualizar contador de tokens
    if (!errorHandled) {
      final tokens = _repository.getSessionTokens();
      final finalMsgs = state.messages
          .map((m) =>
              m.id == modelMsgId ? m.copyWith(isStreaming: false) : m)
          .toList();
      state = state.copyWith(
        messages: finalMsgs,
        isLoading: false,
        totalTokens: tokens,
      );
    }
  }

  static bool _isRateLimitMessage(String msg) {
    final lower = msg.toLowerCase();
    return lower.contains('ocupado') ||
        lower.contains('429') ||
        lower.contains('quota') ||
        lower.contains('rate') ||
        lower.contains('espera');
  }

  void clearError() => state = state.copyWith(error: null);

  void reset() {
    _historyLoaded = false;
    _rateLimitCooldownUntil = null;
    _repository.resetSession();
    state = const ChatState();
  }
}

// ── Provider del chatbot ───────────────────────────────────────────────────
final chatProvider =
    StateNotifierProvider.autoDispose<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(
    sl<SendMessageStreamingUseCase>(),
    sl<GetChatHistoryUseCase>(),
    sl<AiChatRepository>(),
  ),
);
