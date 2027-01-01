import 'dart:convert';
import 'package:http/http.dart' as http;

class XtreamApi {
  XtreamApi({required this.server, required this.username, required this.password});

  final String server;
  final String username;
  final String password;

  String get _base => server.trim().replaceAll(RegExp(r'/+$'), '');

  Uri _uri([Map<String, String>? extra]) {
    final uri = Uri.parse('$_base/player_api.php');
    return uri.replace(queryParameters: {
      'username': username,
      'password': password,
      ...?extra,
    });
  }

  Future<Map<String, dynamic>> authenticate() async {
    final response = await http.get(_uri()).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('El servidor respondió con HTTP ${response.statusCode}.');
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> || data['user_info'] == null) {
      throw Exception('Respuesta Xtream Codes no válida.');
    }
    final info = data['user_info'] as Map<String, dynamic>;
    if (info['auth']?.toString() != '1') {
      throw Exception('El proveedor rechazó el usuario o la contraseña.');
    }
    return info;
  }

  Future<List<dynamic>> getItems(String action) async {
    final response = await http.get(_uri({'action': action}))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw Exception('No se pudo cargar el catálogo (HTTP ${response.statusCode}).');
    }
    final data = jsonDecode(response.body);
    return data is List ? data : <dynamic>[];
  }

  String liveUrl(Map<String, dynamic> item) {
    final id = item['stream_id'].toString();
    final ext = (item['container_extension'] ?? 'ts').toString();
    return '$_base/live/$username/$password/$id.$ext';
  }

  String movieUrl(Map<String, dynamic> item) {
    final id = item['stream_id'].toString();
    final ext = (item['container_extension'] ?? 'mp4').toString();
    return '$_base/movie/$username/$password/$id.$ext';
  }
}
