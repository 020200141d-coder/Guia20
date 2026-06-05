// lib/core/di/injection_container.dart — Lab 15/16/17/18

import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../network/dio_client.dart';
import '../database/app_database.dart';
import '../security/secure_storage_service.dart';

import '../database/daos/sync_queue_dao.dart';
import '../database/daos/location_history_dao.dart';

import '../sync/sync_service.dart';

// Products
import '../../features/products/data/datasources/product_remote_datasource.dart';
import '../../features/products/data/datasources/product_local_datasource.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_products_usecase.dart';
import '../../features/products/domain/usecases/get_product_detail_usecase.dart';
import '../../features/products/domain/usecases/search_products_usecase.dart';

// Artisans
import '../../features/artisans/data/datasources/artisan_remote_datasource.dart';
import '../../features/artisans/data/repositories/artisan_repository_mock.dart';
import '../../features/artisans/domain/repositories/artisan_repository.dart';
import '../../features/artisans/domain/usecases/get_artisans_usecase.dart';

// Favorites
import '../../features/favorites/data/datasources/favorite_local_datasource.dart';
import '../../features/favorites/data/repositories/favorite_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorite_repository.dart';
import '../../features/favorites/domain/usecases/add_favorite_usecase.dart';
import '../../features/favorites/domain/usecases/remove_favorite_usecase.dart';
import '../../features/favorites/domain/usecases/get_favorites_usecase.dart';

// Auth
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/biometric_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/authenticate_biometric_use_case.dart';

// Firebase
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/firebase_auth_repository_impl.dart';
import '../../features/auth/domain/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/usecases/firebase_auth_usecases.dart';

// Location
import '../../features/location/data/datasources/location_datasource.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/domain/usecases/get_current_location_usecase.dart';
import '../../features/location/domain/usecases/watch_location_usecase.dart';

// CAMERA — Lab 18
import '../../features/camera/data/datasources/camera_datasource.dart';
import '../../features/camera/data/repositories/camera_repository_impl.dart';
import '../../features/camera/domain/repositories/camera_repository.dart';
import '../../features/camera/domain/usecases/take_photo_usecase.dart';
import '../../features/camera/domain/usecases/pick_from_gallery_usecase.dart';

// AI CHAT — Lab 19
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/ai_chat/data/datasources/gemini_datasource.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/usecases/send_message_usecase.dart';
import '../../features/ai_chat/domain/usecases/get_chat_history_usecase.dart';

// VISION ANALYSIS — Lab 20
import '../../features/vision_analysis/data/datasources/vision_datasource.dart';
import '../../features/vision_analysis/data/repositories/image_analysis_repository_impl.dart';
import '../../features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import '../../features/vision_analysis/domain/usecases/analyze_image_usecase.dart';

final sl = GetIt.instance;

Future<void> init() async {

  final database = AppDatabase();

  sl.registerSingleton<AppDatabase>(database);

  sl.registerLazySingleton<Dio>(() => DioClient.createDio());

  sl.registerSingleton<SecureStorageService>(SecureStorageService());

  sl.registerLazySingleton(() => Connectivity());

  sl.registerLazySingleton<SyncQueueDao>(
    () => SyncQueueDao(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<SyncService>(
    () => SyncService(
      db: sl<AppDatabase>(),
      syncQueueDao: sl<SyncQueueDao>(),
    ),
  );

  // PRODUCTS

  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(client: sl<Dio>()),
  );

  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(
      sl<AppDatabase>().productsDao,
    ),
  );

  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      localDataSource: sl<ProductLocalDataSource>(),
      remoteDataSource: sl<ProductRemoteDataSource>(),
    ),
  );

  sl.registerFactory(
    () => GetProductsUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => GetProductDetailUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => SearchProductsUseCase(repository: sl()),
  );

  // ARTISANS

  sl.registerLazySingleton<ArtisanRemoteDataSource>(
    () => ArtisanRemoteDataSourceImpl(client: sl<Dio>()),
  );

  sl.registerLazySingleton<ArtisanRepository>(
    () => ArtisanRepositoryMock(),
  );

  sl.registerFactory(
    () => GetArtisansUseCase(repository: sl()),
  );

  // FAVORITES

  sl.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSourceImpl(
      database: sl<AppDatabase>(),
    ),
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
    () => AddFavoriteUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => RemoveFavoriteUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => GetFavoritesUseCase(repository: sl()),
  );

  // AUTH

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: sl<Dio>()),
  );

  sl.registerLazySingleton<AuthLocalDataSourceImpl>(
    () => AuthLocalDataSourceImpl(
      database: sl<AppDatabase>(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSourceImpl>(),
      biometricDataSource: sl<BiometricDataSource>(),
    ),
  );

  sl.registerFactory(
    () => LoginUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => LogoutUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => GetCurrentUserUseCase(repository: sl()),
  );

  // FIREBASE

  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(),
  );

  sl.registerLazySingleton<FirebaseAuthRepository>(
    () => FirebaseAuthRepositoryImpl(dataSource: sl()),
  );

  sl.registerFactory(
    () => SignInWithGoogleUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => SignInWithAppleUseCase(repository: sl()),
  );

  sl.registerFactory(
    () => FirebaseSignOutUseCase(repository: sl()),
  );

  // LOCATION

  sl.registerLazySingleton<LocationHistoryDao>(
    () => LocationHistoryDao(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(historyDao: sl()),
  );

  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(sl()),
  );

  sl.registerFactory(
    () => GetCurrentLocationUseCase(sl()),
  );

  sl.registerFactory(
    () => WatchLocationUseCase(sl()),
  );

  // CAMERA — Lab 18

  sl.registerLazySingleton<CameraDataSource>(
    () => CameraDataSourceImpl(),
  );

  sl.registerLazySingleton<CameraRepository>(
    () => CameraRepositoryImpl(
      sl<CameraDataSource>(),
    ),
  );

  sl.registerFactory(
    () => TakePhotoUseCase(sl()),
  );

  sl.registerFactory(
    () => PickFromGalleryUseCase(sl()),
  );

  // BIOMETRIC — Lab 18

  sl.registerLazySingleton<BiometricDataSource>(
    () => BiometricDataSourceImpl(),
  );

  sl.registerFactory(
  () => AuthenticateBiometricUseCase(
    sl<AuthRepository>(),
  ),
);

  // AI CHAT — Lab 19

  sl.registerLazySingleton<GeminiDataSource>(
    () => GeminiDataSourceImpl(),
  );

  sl.registerLazySingleton<AiChatRepository>(
    () => AiChatRepositoryImpl(
      sl<GeminiDataSource>(),
      FirebaseFirestore.instance,
      
    ),
  );
  

  sl.registerLazySingleton(() => SendMessageStreamingUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetChatHistoryUseCase(sl()));

  // Lab 20: Vision Analysis
  sl.registerLazySingleton<VisionDataSource>(
    () => VisionDataSourceImpl(),
  );
  sl.registerLazySingleton<ImageAnalysisRepository>(
    () => ImageAnalysisRepositoryImpl(
      sl<VisionDataSource>(),
      FirebaseFirestore.instance,
    ),
  );
  sl.registerLazySingleton(() => AnalyzeImageUseCase(sl()));
  sl.registerLazySingleton(() => AskAboutImageUseCase(sl()));

}