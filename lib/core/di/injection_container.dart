// ============================================================================
//  core/di/injection_container.dart  (Labs 15-16 + Actividad de Extensión)
//
//  Orden de registro:
//    1. Infraestructura (DB, DAOs, seguridad, red)
//    2. Firebase (Auth, Firestore, SyncService)
//    3. Features: Products, Favorites, Auth (Firebase), Artisans, Orders
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../network/dio_client.dart';
import '../database/app_database.dart';
import '../database/daos/products_dao.dart';
import '../database/daos/artisans_dao.dart';
import '../database/daos/favorites_dao.dart';
import '../database/daos/sync_queue_dao.dart';
import '../database/daos/cached_users_dao.dart';
import '../database/daos/orders_dao.dart';
import '../database/daos/location_history_dao.dart';
import '../security/secure_storage_service.dart';
import '../security/encryption_service.dart';
import '../sync/sync_service.dart';

// Features — Products
import '../../features/products/data/datasources/product_remote_datasource.dart';
import '../../features/products/data/datasources/product_local_datasource.dart';
import '../../features/products/data/datasources/reviews_remote_datasource.dart';
import '../../features/products/data/repositories/product_repository_mock.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_products_usecase.dart';
import '../../features/products/domain/usecases/get_product_detail_usecase.dart';
import '../../features/products/domain/usecases/search_products_usecase.dart';

// Features — Favorites
import '../../features/favorites/data/datasources/favorite_local_datasource.dart';
import '../../features/favorites/data/repositories/favorite_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorite_repository.dart';
import '../../features/favorites/domain/usecases/add_favorite_usecase.dart';
import '../../features/favorites/domain/usecases/get_favorites_usecase.dart';

// Features — Auth (Firebase)
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/firebase_auth_repository_impl.dart';
import '../../features/auth/domain/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/usecases/firebase_auth_usecases.dart';

// Features — Auth (FakeStore — mantenido para compatibilidad)
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';

// Features — Artisans
import '../../features/artisans/domain/repositories/artisan_repository.dart';
import '../../features/artisans/domain/usecases/get_artisans_usecase.dart';
import '../../features/artisans/data/datasources/artisan_remote_data_source.dart';
import '../../features/artisans/data/repositories/artisan_repository_mock.dart';

// Features — Orders
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/create_order_usecase.dart';
import '../../features/orders/domain/usecases/get_orders_usecase.dart';

// Features — Location (Lab 17)
import '../../features/location/data/datasources/location_datasource.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/domain/usecases/get_current_location_usecase.dart';
import '../../features/location/domain/usecases/watch_location_usecase.dart';

// Features — Camera (Lab 18 + Extensión Storage)
import '../../features/camera/data/datasources/camera_datasource.dart';
import '../../features/camera/data/datasources/storage_datasource.dart';
import '../../features/camera/data/repositories/camera_repository_impl.dart';
import '../../features/camera/data/repositories/storage_repository_impl.dart';
import '../../features/camera/domain/repositories/camera_repository.dart';
import '../../features/camera/domain/repositories/storage_repository.dart';
import '../../features/camera/domain/usecases/take_photo_usecase.dart';
import '../../features/camera/domain/usecases/upload_photo_usecase.dart';

// Features — Biometric (Lab 18)
import '../../features/auth/data/datasources/biometric_datasource.dart';
import '../../features/auth/data/repositories/biometric_repository_impl.dart';
import '../../features/auth/domain/repositories/biometric_repository.dart';
import '../../features/auth/domain/usecases/authenticate_biometric_usecase.dart';

// Features — AI Chat (Lab 19)
import '../../features/ai_chat/data/datasources/gemini_datasource.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/usecases/send_message_usecase.dart';
import '../../features/ai_chat/domain/usecases/get_chat_history_usecase.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ══════════════════════════════════════════════════════════════════════════
  // INFRAESTRUCTURA LOCAL
  // ══════════════════════════════════════════════════════════════════════════

  final database = AppDatabase();
  sl.registerSingleton<AppDatabase>(database);

  sl.registerLazySingleton<ProductsDao>(() => sl<AppDatabase>().productsDao);
  sl.registerLazySingleton<ArtisansDao>(() => sl<AppDatabase>().artisansDao);
  sl.registerLazySingleton<FavoritesDao>(() => sl<AppDatabase>().favoritesDao);
  sl.registerLazySingleton<SyncQueueDao>(() => sl<AppDatabase>().syncQueueDao);
  sl.registerLazySingleton<CachedUsersDao>(
      () => sl<AppDatabase>().cachedUsersDao);
  sl.registerLazySingleton<OrdersDao>(() => sl<AppDatabase>().ordersDao);
  sl.registerLazySingleton<LocationHistoryDao>(
      () => sl<AppDatabase>().locationHistoryDao);

  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  sl.registerLazySingleton<EncryptionService>(() => EncryptionService());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<Dio>(() => DioClient.createDio());

  // ══════════════════════════════════════════════════════════════════════════
  // FIREBASE
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  sl.registerLazySingleton<SyncService>(
    () => SyncService(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
      database: sl<AppDatabase>(),
      syncQueueDao: sl<SyncQueueDao>(),
      connectivity: sl<Connectivity>(),
    ),
  );

  // Firebase Auth datasource + repository + use cases
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(
      auth: sl<FirebaseAuth>(),
      googleSignIn: sl<GoogleSignIn>(),
    ),
  );

  sl.registerLazySingleton<FirebaseAuthRepository>(
    () => FirebaseAuthRepositoryImpl(dataSource: sl<FirebaseAuthDataSource>()),
  );

  sl.registerFactory(
      () => SignInWithGoogleUseCase(repository: sl<FirebaseAuthRepository>()));
  sl.registerFactory(
      () => SignInWithAppleUseCase(repository: sl<FirebaseAuthRepository>()));
  sl.registerFactory(
      () => FirebaseSignOutUseCase(repository: sl<FirebaseAuthRepository>()));
  sl.registerFactory(
      () => GetFirebaseCurrentUserUseCase(
          repository: sl<FirebaseAuthRepository>()));

  // Reviews datasource (Actividad de Extensión)
  sl.registerLazySingleton<ReviewsDataSource>(
    () => ReviewsRemoteDataSourceImpl(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: PRODUCTS
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(client: sl<Dio>()),
  );
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(productsDao: sl<ProductsDao>()),
  );
  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryMock());

  sl.registerFactory(
      () => GetProductsUseCase(repository: sl<ProductRepository>()));
  sl.registerFactory(
      () => GetProductDetailUseCase(repository: sl<ProductRepository>()));
  sl.registerFactory(
      () => SearchProductsUseCase(repository: sl<ProductRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: FAVORITES (con SyncService — Lab 16)
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSourceImpl(favoritesDao: sl<FavoritesDao>()),
  );

  sl.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(
      localDataSource: sl<FavoriteLocalDataSource>(),
      syncQueueDao: sl<SyncQueueDao>(),
      connectivity: sl<Connectivity>(),
      syncService: sl<SyncService>(),
    ),
  );

  sl.registerFactory(
      () => AddFavoriteUseCase(repository: sl<FavoriteRepository>()));
  sl.registerFactory(
      () => RemoveFavoriteUseCase(repository: sl<FavoriteRepository>()));
  sl.registerFactory(
      () => GetFavoritesUseCase(repository: sl<FavoriteRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: AUTH (FakeStore — mantenido para compatibilidad)
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: sl<Dio>()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      secureStorage: sl<SecureStorageService>(),
      database: sl<AppDatabase>(),
    ),
  );

  sl.registerFactory(() => LoginUseCase(repository: sl<AuthRepository>()));
  sl.registerFactory(() => LogoutUseCase(repository: sl<AuthRepository>()));
  sl.registerFactory(
      () => GetCurrentUserUseCase(repository: sl<AuthRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: ARTISANS
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<ArtisanRemoteDataSource>(
    () => ArtisanRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ArtisanRepository>(() => ArtisanRepositoryMock());
  sl.registerLazySingleton(() => GetArtisansUseCase(sl()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: ORDERS (Actividad de Extensión)
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      ordersDao: sl<OrdersDao>(),
      syncQueueDao: sl<SyncQueueDao>(),
      connectivity: sl<Connectivity>(),
      syncService: sl<SyncService>(),
    ),
  );

  sl.registerFactory(
      () => CreateOrderUseCase(repository: sl<OrderRepository>()));
  sl.registerFactory(() => GetOrdersUseCase(repository: sl<OrderRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: LOCATION (Lab 17)
  // ══════════════════════════════════════════════════════════════════════════

  // DataSource — única clase que importa geolocator; persiste en Drift (Extensión)
  sl.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(
      historyDao: sl<LocationHistoryDao>(),
      auth: sl<FirebaseAuth>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(sl<LocationDataSource>()),
  );

  // Expose también como LocationRepositoryImpl para el controller
  sl.registerLazySingleton<LocationRepositoryImpl>(
    () => sl<LocationRepository>() as LocationRepositoryImpl,
  );

  // Use Cases
  sl.registerLazySingleton(
      () => GetCurrentLocationUseCase(sl<LocationRepository>()));
  sl.registerLazySingleton(
      () => WatchLocationUseCase(sl<LocationRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: CAMERA (Lab 18)
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<CameraDataSource>(
    () => CameraDataSourceImpl(),
  );
  sl.registerLazySingleton<CameraRepository>(
    () => CameraRepositoryImpl(sl<CameraDataSource>()),
  );
  sl.registerLazySingleton(() => TakePhotoUseCase(sl<CameraRepository>()));
  sl.registerLazySingleton(
      () => PickFromGalleryUseCase(sl<CameraRepository>()));

  // Storage — Extensión Lab 18
  sl.registerLazySingleton<StorageDataSource>(
    () => StorageDataSourceImpl(sl<FirebaseStorage>()),
  );
  sl.registerLazySingleton<StorageRepository>(
    () => StorageRepositoryImpl(sl<StorageDataSource>()),
  );
  sl.registerLazySingleton(
      () => UploadPhotoUseCase(sl<StorageRepository>()));

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: BIOMETRIC (Lab 18)
  // ══════════════════════════════════════════════════════════════════════════

  sl.registerLazySingleton<BiometricDataSource>(
    () => BiometricDataSourceImpl(),
  );
  sl.registerLazySingleton<BiometricRepository>(
    () => BiometricRepositoryImpl(sl<BiometricDataSource>()),
  );
  sl.registerLazySingleton(
    () => AuthenticateBiometricUseCase(sl<BiometricRepository>()),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE: AI CHAT — "Tupac" (Lab 19)
  // ══════════════════════════════════════════════════════════════════════════

  // DataSource — instancia única del modelo Gemini y la ChatSession
  sl.registerLazySingleton<GeminiDataSource>(
    () => GeminiDataSourceImpl(),
  );

  // Repositorio — combina GeminiDataSource + FirebaseFirestore (historial)
  sl.registerLazySingleton<AiChatRepository>(
    () => AiChatRepositoryImpl(
      sl<GeminiDataSource>(),
      sl<FirebaseFirestore>(), // ya registrado en Lab 16
    ),
  );

  // Use Cases
  sl.registerLazySingleton(
      () => SendMessageStreamingUseCase(sl<AiChatRepository>()));
  sl.registerLazySingleton(
      () => SendMessageUseCase(sl<AiChatRepository>()));
  sl.registerLazySingleton(
      () => GetChatHistoryUseCase(sl<AiChatRepository>()));
}
