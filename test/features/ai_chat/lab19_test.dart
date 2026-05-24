// ============================================================================
//  test/features/ai_chat/lab19_test.dart  (Lab 19 + Extensión)
//
//  12 tests en 5 grupos:
//    Grupo 1 — ChatMessageEntity: reglas de negocio (4 tests)
//    Grupo 2 — SendMessageStreamingUseCase: streaming (2 tests)
//    Grupo 3 — SendMessageUseCase: respuesta completa (2 tests)
//    Grupo 4 — GetChatHistoryUseCase: historial Firestore (2 tests)
//    Grupo 5 — ChatNotifier: ciclo de vida (2 tests) ← Extensión
//
//  Ejecutar:
//    dart run build_runner build --delete-conflicting-outputs
//    flutter test test/features/ai_chat/lab19_test.dart -v
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas_lab13/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas_lab13/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:artesanias_andinas_lab13/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas_lab13/features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import 'package:artesanias_andinas_lab13/features/ai_chat/presentation/controllers/chat_controller.dart';
import 'package:artesanias_andinas_lab13/core/errors/failures.dart';

import 'lab19_test.mocks.dart';

@GenerateMocks([AiChatRepository])
void main() {
  late MockAiChatRepository mockRepo;
  late SendMessageStreamingUseCase sendStreaming;
  late SendMessageUseCase sendMessage;
  late GetChatHistoryUseCase getHistory;

  // Mensajes de ejemplo para los tests
  final tUserMsg = ChatMessageEntity(
    id: 'usr-001',
    text: '¿Qué es un mate burilado?',
    role: MessageRole.user,
    timestamp: DateTime(2026, 5, 19),
  );

  final tModelMsg = ChatMessageEntity(
    id: 'mdl-001',
    text: 'El mate burilado es una artesanía tradicional peruana...',
    role: MessageRole.model,
    timestamp: DateTime(2026, 5, 19),
  );

  setUp(() {
    mockRepo = MockAiChatRepository();
    sendStreaming = SendMessageStreamingUseCase(mockRepo);
    sendMessage = SendMessageUseCase(mockRepo);
    getHistory = GetChatHistoryUseCase(mockRepo);
  });

  // ── GRUPO 1: ChatMessageEntity — reglas de negocio ─────────────────────
  group('ChatMessageEntity — reglas de negocio', () {
    test('isFromModel: true para mensajes del modelo', () {
      expect(tModelMsg.isFromModel, isTrue);
    });

    test('isFromModel: false para mensajes del usuario', () {
      expect(tUserMsg.isFromModel, isFalse);
    });

    test('isNotEmpty: false para texto vacío o solo espacios', () {
      final empty = ChatMessageEntity(
        id: 'e1',
        text: '   ',
        role: MessageRole.user,
        timestamp: DateTime.now(),
      );
      expect(empty.isNotEmpty, isFalse);
    });

    test('copyWith actualiza texto manteniendo el rol original', () {
      final updated = tModelMsg.copyWith(text: 'Nueva respuesta');
      expect(updated.text, 'Nueva respuesta');
      expect(updated.role, MessageRole.model);
      expect(updated.id, tModelMsg.id);
    });
  });

  // ── GRUPO 2: SendMessageStreamingUseCase ──────────────────────────────
  group('SendMessageStreamingUseCase — streaming', () {
    test('emite tokens del repositorio correctamente', () async {
      final tokens = ['El mate', ' burilado', ' es...'];
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.fromIterable(
          tokens.map((t) => Right<Failure, String>(t))));

      final result = sendStreaming(
          const SendMessageParams(message: '¿Qué es un mate burilado?'));
      final emitted = await result.toList();

      expect(emitted.length, 3);
      expect(emitted[0].getOrElse(() => ''), 'El mate');
    });

    test('emite Left(AiChatFailure) en caso de error', () async {
      const failure = AiChatFailure(message: 'Sin conexión');
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.value(const Left(failure)));

      final result =
          sendStreaming(const SendMessageParams(message: 'test'));
      final emitted = await result.toList();

      expect(emitted[0].isLeft(), isTrue);
    });
  });

  // ── GRUPO 3: SendMessageUseCase ────────────────────────────────────────
  group('SendMessageUseCase — respuesta completa', () {
    test('retorna ChatMessageEntity cuando el repositorio tiene éxito',
        () async {
      when(mockRepo.sendMessage(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) async => Right(tModelMsg));

      final result = await sendMessage(
          const SendMessageParams(message: '¿Qué es?'));

      expect(result, Right(tModelMsg));
    });

    test('retorna AiChatFailure cuando Gemini falla', () async {
      const failure = AiChatFailure(message: 'API error 500');
      when(mockRepo.sendMessage(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) async => const Left(failure));

      final result =
          await sendMessage(const SendMessageParams(message: 'test'));

      expect(result.isLeft(), isTrue);
    });
  });

  // ── GRUPO 4: GetChatHistoryUseCase ─────────────────────────────────────
  group('GetChatHistoryUseCase — historial Firestore', () {
    test('retorna lista de mensajes del historial', () async {
      when(mockRepo.getChatHistory(any))
          .thenAnswer((_) async => Right([tUserMsg, tModelMsg]));

      final result = await getHistory('user-123');

      expect(result.getOrElse(() => []).length, 2);
    });

    test('retorna FirestoreHistoryFailure si Firestore falla', () async {
      const failure =
          FirestoreHistoryFailure(message: 'Permission denied');
      when(mockRepo.getChatHistory(any))
          .thenAnswer((_) async => const Left(failure));

      final result = await getHistory('user-123');

      expect(result.isLeft(), isTrue);
    });
  });

  // ── GRUPO 5: ChatNotifier — ciclo de vida (Extensión) ─────────────────
  group('ChatNotifier — ciclo de vida', () {
    test('estado inicial tiene lista vacía, sin carga y 0 tokens', () {
      final notifier = ChatNotifier(
        SendMessageStreamingUseCase(mockRepo),
        GetChatHistoryUseCase(mockRepo),
        mockRepo,
      );

      expect(notifier.state.messages, isEmpty);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.totalTokens, 0);

      notifier.dispose();
    });

    test(
        'sendMessage agrega exactamente 2 mensajes en orden: usuario → modelo',
        () async {
      // Simular respuesta streaming con 3 tokens y 150 tokens consumidos
      when(mockRepo.sendMessageStreaming(
        message: anyNamed('message'),
        productContext: anyNamed('productContext'),
      )).thenAnswer((_) => Stream.fromIterable([
            const Right<Failure, String>('El mate'),
            const Right<Failure, String>(' burilado'),
            const Right<Failure, String>(' es una artesanía tradicional peruana'),
          ]));
      when(mockRepo.getSessionTokens()).thenReturn(150);

      final notifier = ChatNotifier(
        SendMessageStreamingUseCase(mockRepo),
        GetChatHistoryUseCase(mockRepo),
        mockRepo,
      );

      await notifier.sendMessage(text: '¿Qué es un mate burilado?');

      // Verificar que hay exactamente 2 mensajes
      expect(notifier.state.messages.length, 2);

      // El primer mensaje es del usuario
      expect(notifier.state.messages[0].role, MessageRole.user);
      expect(notifier.state.messages[0].text, '¿Qué es un mate burilado?');

      // El segundo mensaje es del modelo con los tokens concatenados
      expect(notifier.state.messages[1].role, MessageRole.model);
      expect(notifier.state.messages[1].isStreaming, isFalse);

      // El estado de carga ha terminado y los tokens se actualizaron
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.totalTokens, 150);

      notifier.dispose();
    });
  });
}
