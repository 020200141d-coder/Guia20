// lib/core/sync/sync_service.dart — Lab 16: Sincronización Firestore ↔ Drift
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../database/daos/sync_queue_dao.dart';
import '../../features/products/data/models/product_firestore_model.dart';

class SyncResult {
  final bool success;
  final int synced;
  final String? message;

  const SyncResult({required this.success, required this.synced, this.message});

  factory SyncResult.empty() =>
      const SyncResult(success: true, synced: 0);

  factory SyncResult.failure(String msg) =>
      SyncResult(success: false, synced: 0, message: msg);

  bool get isEmpty => success && synced == 0;

  @override
  String toString() =>
      'SyncResult(success: $success, synced: $synced, message: $message)';
}

class SyncService {
  final FirebaseFirestore _firestore;
  final AppDatabase _db;
  final SyncQueueDao _syncQueueDao;

  SyncService({
    FirebaseFirestore? firestore,
    required AppDatabase db,
    required SyncQueueDao syncQueueDao,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _db = db,
        _syncQueueDao = syncQueueDao;

  // ── Firestore → Drift (productos) ────────────────────────────────────
  Future<SyncResult> syncProductsFromCloud() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      int count = 0;
      for (final doc in snapshot.docs) {
        try {
          final companion = ProductModelFirestore.fromFirestore(doc)
              .toDriftCompanion();
          await _db.into(_db.products).insertOnConflictUpdate(companion);
          count++;
        } catch (e) {
          debugPrint('Error sincronizando producto ${doc.id}: $e');
        }
      }
      return SyncResult(success: true, synced: count);
    } catch (e) {
      return SyncResult.failure('syncProductsFromCloud falló: $e');
    }
  }

  // ── Firestore tiempo real → Drift ─────────────────────────────────────
  Stream<List<Map<String, dynamic>>> listenToProductChanges() {
    return _firestore.collection('products').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList(),
        );
  }

  // ── Drift → Firestore (favorito individual) ───────────────────────────
  Future<SyncResult> syncFavoriteToCloud(
      int productId, String productName) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return SyncResult.failure('Usuario no autenticado');

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc(productId.toString())
          .set({
        'productId': productId,
        'productName': productName,
        'addedAt': FieldValue.serverTimestamp(),
      });
      return const SyncResult(success: true, synced: 1);
    } catch (e) {
      return SyncResult.failure('syncFavoriteToCloud falló: $e');
    }
  }

  // ── Drift → Firestore (eliminar favorito) ─────────────────────────────
  Future<SyncResult> removeFavoriteFromCloud(int productId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return SyncResult.failure('Usuario no autenticado');

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc(productId.toString())
          .delete();
      return const SyncResult(success: true, synced: 1);
    } catch (e) {
      return SyncResult.failure('removeFavoriteFromCloud falló: $e');
    }
  }

  // ── Firestore → Drift (favoritos al iniciar sesión nuevo dispositivo) ──
  Future<SyncResult> syncFavoritesFromCloud() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return SyncResult.failure('Usuario no autenticado');

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .get();

      int count = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final productId = data['productId'] as int? ?? 0;
        final productName = data['productName'] as String? ?? '';
        if (productId > 0) {
          await _db.favoritesDao.addFavorite(
              productId: productId, productName: productName);
          count++;
        }
      }
      return SyncResult(success: true, synced: count);
    } catch (e) {
      return SyncResult.failure('syncFavoritesFromCloud falló: $e');
    }
  }

  // ── Procesar sync_queue al recuperar conectividad ─────────────────────
  Future<SyncResult> processSyncQueue() async {
    try {
      final pending = await _syncQueueDao.getPending();
      int count = 0;
      for (final item in pending) {
        try {
          if (item.entityType == 'favorite' || item.entityType == 'product') {
            if (item.operation == 'add_favorite') {
              await syncFavoriteToCloud(item.entityId, '');
            } else if (item.operation == 'remove_favorite') {
              await removeFavoriteFromCloud(item.entityId);
            }
            await _syncQueueDao.markAsDone(item.id);
            count++;
          }
        } catch (e) {
          await _syncQueueDao.incrementRetry(item.id);
          debugPrint('Error procesando queue item ${item.id}: $e');
        }
      }
      return SyncResult(success: true, synced: count);
    } catch (e) {
      return SyncResult.failure('processSyncQueue falló: $e');
    }
  }
}
