import 'dart:convert';
import 'package:http/http.dart' as http;

class XtreamApi {
  XtreamApi(this.server);
  final dynamic server;

  Uri _endpoint(String action) {
    final base = server.url.toString().replaceAll(RegExp(r'/+$'), '');
    final query = <String, String>{'username': server.username.toString(), 'password': server.password.toString(), if (action.isNotEmpty) 'action': action};
    return Uri.parse(base + '/player_api.php').replace(queryParameters: query);
  }

  Future<dynamic> _get(String action) async {
    final response = await http.get(_endpoint(action)).timeout(const Duration(seconds: 35));
    if (response.statusCode != 200) throw Exception('El servidor respondió HTTP ${response.statusCode}. Verifica la URL y los datos de acceso.');
    dynamic data;
    try { data = jsonDecode(response.body); } catch (_) { throw Exception('El servidor no devolvió una respuesta IPTV válida.'); }
    if (data is Map && data['user_info'] is Map) {
      final info = data['user_info'] as Map;
      if (info['auth']?.toString() == '0') throw Exception('Usuario o contraseña incorrectos.');
      if (info['status'] != null && info['status'].toString().toLowerCase() != 'active') throw Exception('La cuenta IPTV no está activa.');
    }
    return data;
  }

  Future<void> authenticate() async {
    final data = await _get('');
    if (data is! Map || data['user_info'] is! Map || data['user_info']['auth']?.toString() != '1') {
      throw Exception('No se pudo validar la cuenta. Revisa URL, usuario y contraseña.');
    }
  }

  Future<List<dynamic>> getItems(String type) async {
    final action = switch (type) {
      'live' => 'get_live_streams',
      'movies' => 'get_vod_streams',
      'series' => 'get_series',
      _ => throw Exception('Categoría IPTV no válida.')
    };
    final data = await _get(action);
    if (data is! List) throw Exception('El servidor no devolvió una lista de contenido válida.');
    return data.map((entry) {
      final item = Map<String, dynamic>.from(entry as Map);
      item['stream_id'] = item['stream_id'] ?? item['series_id'];
      item['name'] = item['name'] ?? item['title'] ?? 'Sin título';
      return item;
    }).toList();
  }

  String liveUrl(Map<String, dynamic> item) {
    final base = server.url.toString().replaceAll(RegExp(r'/+$'), '');
    return base + '/' + Uri.encodeComponent(server.username.toString()) + '/' + Uri.encodeComponent(server.password.toString()) + '/' + Uri.encodeComponent(item['stream_id'].toString()) + '.ts';
  }

  String movieUrl(Map<String, dynamic> item) {
    final base = server.url.toString().replaceAll(RegExp(r'/+$'), '');
    final ext = (item['container_extension'] ?? 'mp4').toString().replaceAll('.', '');
    return base + '/' + Uri.encodeComponent(server.username.toString()) + '/' + Uri.encodeComponent(server.password.toString()) + '/' + Uri.encodeComponent(item['stream_id'].toString()) + '.' + ext;
  }
}
