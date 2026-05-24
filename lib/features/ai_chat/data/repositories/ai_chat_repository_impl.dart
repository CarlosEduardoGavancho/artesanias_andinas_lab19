// ============================================================================
//  features/ai_chat/data/repositories/ai_chat_repository_impl.dart  (Lab 19)
//
//  Implementación de AiChatRepository.
//  Combina GeminiDataSource (IA) + FirebaseFirestore (historial).
//  Envuelve todo en Either<Failure, T> para manejo funcional de errores.
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../datasources/gemini_datasource.dart';
import '../models/chat_message_model.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final GeminiDataSource _gemini;
  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  AiChatRepositoryImpl(this._gemini, this._firestore);

  // ── STREAMING ─────────────────────────────────────────────────────────
  @override
  Stream<Either<Failure, String>> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    try {
      yield* _gemini
          .sendMessageStreaming(
              message: message, productContext: productContext)
          .map<Either<Failure, String>>((chunk) => Right(chunk));
    } catch (e) {
      yield Left(AiChatFailure(message: e.toString()));
    }
  }

  // ── RESPUESTA COMPLETA ────────────────────────────────────────────────
  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage({
    required String message,
    String? productContext,
  }) async {
    try {
      final text = await _gemini.sendMessage(
          message: message, productContext: productContext);
      return Right(ChatMessageModel(
        id: _uuid.v4(),
        text: text,
        role: MessageRole.model,
        timestamp: DateTime.now(),
        productId: productContext,
      ));
    } catch (e) {
      return Left(AiChatFailure(message: e.toString()));
    }
  }

  // ── HISTORIAL FIRESTORE ───────────────────────────────────────────────
  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory(
      String userId) async {
    try {
      final snap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .orderBy('timestamp', descending: false)
          .limit(50) // últimos 50 mensajes
          .get();

      final msgs =
          snap.docs.map(ChatMessageModel.fromFirestore).toList();
      return Right(msgs);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveMessage({
    required String userId,
    required ChatMessageEntity message,
  }) async {
    try {
      // Convertir entidad genérica a modelo con toFirestore()
      final model = message is ChatMessageModel
          ? message
          : ChatMessageModel.fromEntity(message);

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .doc(message.id)
          .set(model.toFirestore());
      return const Right(unit);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  void resetSession() => _gemini.resetSession();

  @override
  int getSessionTokens() => _gemini.sessionTokens;
}
