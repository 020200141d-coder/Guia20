import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../domain/entities/craft_analysis_entity.dart';

const _promptRapido = '''
Analiza esta imagen de una artesanía andina en exactamente 3 líneas:
1. TIPO: ¿Qué tipo de artesanía es?
2. TÉCNICA: ¿Qué técnica artesanal se usó?
3. ORIGEN: ¿De qué región andina podría ser?
Sé conciso y preciso.''';

const _promptDetallado = '''
Eres un experto en artesanías andinas del Perú. Analiza esta imagen en detalle:

## Identificación
- Tipo de artesanía:
- Técnica principal:
- Materiales probables:

## Origen Cultural
- Región andina probable:

## Valor y Mercado
- Rango de precio estimado (USD):
''';

abstract class VisionDataSource {
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  });

  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  });

  Stream<String> compareImages({
    required List<Uint8List> imagesBytes,
    required String question,
  });
}

class VisionDataSourceImpl implements VisionDataSource {
  late final GenerativeModel _model;

  VisionDataSourceImpl() {
    const apiKey = 'AIzaSyDdIMm7n9jB5bK1Pj4cD3wuN3ON3C2UM2s';  // ← tu API Key real
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',  // ← MISMO QUE USA TU COMPAÑERO
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 1024,
      ),
    );
  }

  @override
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) async* {
    String prompt = mode == AnalysisMode.quick ? _promptRapido : _promptDetallado;

    if (productContext != null) {
      prompt = "Contexto del producto: $productContext\n\n$prompt";
    }

    final content = [
      Content.text(prompt),
      Content.data('image/jpeg', imageBytes),
    ];

    final response = await _model.generateContent(content);
    final text = response.text;
    
    if (text != null && text.isNotEmpty) {
      yield text;
    }
  }

  @override
  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) async* {
    final prompt = "Responde: $question";

    final content = [
      Content.text(prompt),
      Content.data('image/jpeg', imageBytes),
    ];

    final response = await _model.generateContent(content);
    final text = response.text;
    
    if (text != null && text.isNotEmpty) {
      yield text;
    }
  }

  @override
  Stream<String> compareImages({
    required List<Uint8List> imagesBytes,
    required String question,
  }) async* {
    final content = <Content>[];
    
    content.add(Content.text(question));
    
    for (int i = 0; i < imagesBytes.length; i++) {
      content.add(Content.data('image/jpeg', imagesBytes[i]));
    }
    
    final response = await _model.generateContent(content);
    final text = response.text;
    
    if (text != null && text.isNotEmpty) {
      yield text;
    }
  }
}