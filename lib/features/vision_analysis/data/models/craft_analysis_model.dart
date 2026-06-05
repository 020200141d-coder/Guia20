import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/craft_analysis_entity.dart';

class CraftAnalysisModel extends CraftAnalysisEntity {
  const CraftAnalysisModel({
    required super.id,
    required super.imagePath,
    required super.analysisText,
    required super.mode,
    required super.analyzedAt,
    super.isStreaming,
    super.customQuestion,
    super.productId,
  });

  factory CraftAnalysisModel.initial({
    required String imagePath,
    required AnalysisMode mode,
    String? customQuestion,
  }) => CraftAnalysisModel(
    id: const Uuid().v4(),
    imagePath: imagePath,
    analysisText: "",
    mode: mode,
    analyzedAt: DateTime.now(),
    isStreaming: true,
    customQuestion: customQuestion,
  );

  factory CraftAnalysisModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CraftAnalysisModel(
      id: doc.id,
      imagePath: d['imagePath'] as String,
      analysisText: d['analysisText'] as String,
      mode: AnalysisMode.values.byName(d['mode'] as String),
      analyzedAt: (d['analyzedAt'] as Timestamp).toDate(),
      customQuestion: d['customQuestion'] as String?,
      productId: d['productId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'imagePath': imagePath,
    'analysisText': analysisText,
    'mode': mode.name,
    'analyzedAt': Timestamp.fromDate(analyzedAt),
    if (customQuestion != null) 'customQuestion': customQuestion,
    if (productId != null) 'productId': productId,
  };
}