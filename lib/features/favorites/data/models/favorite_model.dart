import '../../domain/entities/favorite_entity.dart';

class FavoriteModel {
  final int id;
  final int productId;
  final String productName;
  final int addedAt;

  const FavoriteModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.addedAt,
  });

  /// 🔥 FROM DRIFT (LOCAL DB)
  factory FavoriteModel.fromDrift(dynamic e) {
    return FavoriteModel(
      id: e.id,
      productId: e.productId,
      productName: e.productName,
      addedAt: e.addedAt,
    );
  }

  /// 🔥 TO ENTITY (DOMINIO)
  FavoriteEntity toEntity() {
    return FavoriteEntity(
      id: id,
      productId: productId,
      productName: productName,
      addedAt: DateTime.fromMillisecondsSinceEpoch(addedAt),
    );
  }
}