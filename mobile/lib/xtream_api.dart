import 'dart:convert';
import 'package:http/http.dart' as http;

class XtreamApi {
  XtreamApi();

  // Set at build time:
  // flutter build apk --dart-define=MASTER_PLAYER_API_URL=https://your-domain.example
  static const _apiBase = String.fromEnvironment('MASTER_PLAYER_API_URL');

  Uri _uri(String path, [Map<String, String>? query]) {
    if (_apiBase.isEmpty) {
      throw Exception('La aplicación todavía no tiene configurada la dirección del servicio Master Player.');
    }
    final base = _apiBase.replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<void> authenticate() async {
    final response = await http.get(_uri('/api/servers/primary'))
        .timeout(const Duration(seconds: 25));
    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body is Map ? (body['error'] ?? 'No se pudo conectar al servidor.') : 'No se pudo conectar al servidor.');
    }
  }

  Future<List<dynamic>> getItems(String type) async {
    final response = await http.get(_uri('/api/catalog', {'type': type}))
        .timeout(const Duration(seconds: 40));
    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body is Map ? (body['error'] ?? 'No se pudo cargar el contenido.') : 'No se pudo cargar el contenido.');
    }
    return body is Map && body['items'] is List ? body['items'] as List<dynamic> : <dynamic>[];
  }

  String liveUrl(Map<String, dynamic> item) =>
      _uri('/api/stream/live/${item['stream_id']}').toString();

  String movieUrl(Map<String, dynamic> item) =>
      _uri('/api/stream/movie/${item['stream_id']}', {
        'ext': (item['container_extension'] ?? 'mp4').toString(),
      }).toString();
}
