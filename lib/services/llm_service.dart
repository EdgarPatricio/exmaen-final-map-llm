import 'dart:convert';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/request/request.dart';
import 'secrets.dart';

class LlmService extends GetConnect {
  static const _apiKey = groqApiKey;

  static const _apiBase = 'https://api.groq.com/openai/v1';
  static const _model = 'openai/gpt-oss-120b';

  bool get ready => _apiKey.isNotEmpty;

  @override
  void onInit() {
    httpClient.baseUrl = _apiBase;
    httpClient.timeout = const Duration(seconds: 20);
    httpClient.addRequestModifier<dynamic>((Request request) {
      request.headers['Authorization'] = 'Bearer $_apiKey';
      request.headers['Content-Type'] = 'application/json';
      return request;
    });
    super.onInit();
  }

  Future<Map<String, dynamic>?> command(String prompt) async {
    if (!ready) return null;
    final body = {
      'model': _model,
      'temperature': 0,
      'response_format': {'type': 'json_object'},
      'messages': [
        {'role': 'system', 'content': _sys},
        {'role': 'user', 'content': prompt},
      ],
    };
    final res = await post('/chat/completions', jsonEncode(body));
    if (!res.isOk) return null;
    final content = res.body['choices'][0]['message']['content'] as String;
    print(content); // para depuración y validacion de lo qeu devuelve el LLM
    try {
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static const _sys = '''
      Responde SOLO con UN objeto JSON válido de UNO de estos tipos:
      {"type":"add_marker","lat":<num>,"lng":<num>,"title":<string opc>,"markerId":<string opc>}
      {"type":"remove_marker","markerId":<string>}
      {"type":"clear_markers"}
      {"type":"move_camera","lat":<num>,"lng":<num>,"zoom":<num opc>}

      Reglas estrictas:
      - No inventes ni redondees coordenadas. Si el usuario da lat,lng, usa esos mismos valores exactos.
      - Mantén el orden "lat, lng".
      - Conserva el signo negativo exactamente.
      - Si hay decimales, no recortes. Devuelve el número tal como llega.
      ''';
}
