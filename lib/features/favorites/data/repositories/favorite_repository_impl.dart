// lib/features/favorites/data/repositories/favorite_repository_impl.dart
// Lab 16 — Drift + Firestore sincronización bidireccional

import 'package:dartz/dartz.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/database/daos/sync_queue_dao.dart';
import '../../../../core/sync/sync_service.dart';

import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_local_datasource.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {

  final FavoriteLocalDataSource localDataSource;
  final SyncQueueDao syncQueueDao;
  final Connectivity connectivity;
  final SyncService syncService;

  const FavoriteRepositoryImpl({
    required this.localDataSource,
    required this.syncQueueDao,
    required this.connectivity,
    required this.syncService,
  });

  @override
  Future<Either<Failure, List<FavoriteEntity>>> getFavorites() async {

    try {

      final models =
          await localDataSource.getFavorites();

      return Right(
        models.map((m) => m.toEntity()).toList(),
      );

    } on DatabaseException catch (e) {

      return Left(
        DatabaseFailure(message: e.message),
      );
    }
  }

  @override
  Future<Either<Failure, void>> addFavorite(
    int productId,
    String productName,
  ) async {

    try {

      // 1. Guardar en Drift (garantía offline)
      await localDataSource.addFavorite(
        productId,
        productName,
      );

      final result =
          await connectivity.checkConnectivity();

      // ✅ connectivity_plus ahora devuelve List<ConnectivityResult>
      if (!result.contains(ConnectivityResult.none)) {

        // 2. Online → sincronizar con Firestore
        syncService.syncFavoriteToCloud(
          productId,
          productName,
        );

      } else {

        // 3. Offline → encolar para sincronizar después
        await syncQueueDao.addToQueue(
          operation: 'add_favorite',
          entityType: 'favorite',
          entityId: productId,
          payload: productName,
        );
      }

      return const Right(null);

    } on DatabaseException catch (e) {

      return Left(
        DatabaseFailure(message: e.message),
      );
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(
    int productId,
  ) async {

    try {

      // 1. Eliminar de Drift
      await localDataSource.removeFavorite(
        productId,
      );

      final result =
          await connectivity.checkConnectivity();

      // ✅ connectivity_plus ahora devuelve List<ConnectivityResult>
      if (!result.contains(ConnectivityResult.none)) {

        // 2. Online → eliminar de Firestore
        syncService.removeFavoriteFromCloud(
          productId,
        );

      } else {

        // 3. Offline → encolar
        await syncQueueDao.addToQueue(
          operation: 'remove_favorite',
          entityType: 'favorite',
          entityId: productId,
        );
      }

      return const Right(null);

    } on DatabaseException catch (e) {

      return Left(
        DatabaseFailure(message: e.message),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(
    int productId,
  ) async {

    try {

      final result =
          await localDataSource.isFavorite(
        productId,
      );

      return Right(result);

    } on DatabaseException catch (e) {

      return Left(
        DatabaseFailure(message: e.message),
      );
    }
  }
}