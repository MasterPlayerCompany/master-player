import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'xtream_api.dart';

const _storage = FlutterSecureStorage();
const _purple = Color(0xFFA78BFA);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const MasterPlayerApp());
}

class MasterPlayerApp extends StatelessWidget {
  const MasterPlayerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Master Player',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: _purple, brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF080910),
      useMaterial3: true,
    ),
    home: const ServerSelectionScreen(),
  );
}

class ServerSelectionScreen extends StatelessWidget {
  const ServerSelectionScreen({super.key});

  void _selectServer(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.play_circle_fill_rounded, size: 76, color: _purple),
          const SizedBox(height: 16),
          const Text('MASTER PLAYER', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 8),
          const Text('Selecciona el servidor al que deseas conectarte', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 30),
          Card(
            color: const Color(0xFF171827),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _selectServer(context),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Row(children: [
                  CircleAvatar(backgroundColor: Color(0x33A78BFA), child: Icon(Icons.dns_rounded, color: _purple)),
                  SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Servidor principal', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text('Proveedor Xtream Codes', style: TextStyle(color: Colors.white60)),
                  ])),
                  Icon(Icons.chevron_right_rounded, color: _purple, size: 30),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('1 servidor disponible', style: TextStyle(color: Colors.white38, fontSize: 12)),
        ]),
      ),
    )),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _server = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() { super.initState(); _restore(); }

  Future<void> _restore() async {
    final values = await Future.wait([
      _storage.read(key: 'xtream_server'),
      _storage.read(key: 'xtream_username'),
      _storage.read(key: 'xtream_password'),
    ]);
    if (!mounted) return;
    _server.text = values[0] ?? '';
    _username.text = values[1] ?? '';
    _password.text = values[2] ?? '';
    if (_server.text.isNotEmpty && _username.text.isNotEmpty && _password.text.isNotEmpty) {
      _connect();
    }
  }

  Future<void> _connect() async {
    if (_server.text.trim().isEmpty || _username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Completa la URL del servidor, el usuario y la contraseña.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final api = XtreamApi(server: _server.text.trim(), username: _username.text.trim(), password: _password.text);
      await api.authenticate();
      await _storage.write(key: 'xtream_server', value: _server.text.trim());
      await _storage.write(key: 'xtream_username', value: _username.text.trim());
      await _storage.write(key: 'xtream_password', value: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => CatalogScreen(api: api)));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() { _server.dispose(); _username.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Servidor principal'), leading: IconButton(
      tooltip: 'Volver a servidores',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => Navigator.of(context).pop(),
    )),
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(28), children: [
        const Icon(Icons.dns_rounded, size: 58, color: _purple),
        const SizedBox(height: 14),
        const Text('CONECTAR AL SERVIDOR', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        const Text('Introduce tus datos de acceso Xtream Codes', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 32),
        TextField(controller: _server, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'URL del servidor', hintText: 'http://servidor:puerto', prefixIcon: Icon(Icons.dns_outlined), border: OutlineInputBorder())),
        const SizedBox(height: 14),
        TextField(controller: _username, decoration: const InputDecoration(labelText: 'Usuario', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
        const SizedBox(height: 14),
        TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Contraseña', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
        if (_error != null) ...[const SizedBox(height: 14), Text(_error!, style: const TextStyle(color: Colors.redAccent))],
        const SizedBox(height: 22),
        SizedBox(height: 52, child: FilledButton(onPressed: _busy ? null : _connect, child: _busy ? const CircularProgressIndicator() : const Text('Conectar'))),
        const SizedBox(height: 14),
        const Text('Tus datos se guardan de forma segura en este dispositivo. Usa únicamente listas y contenido que tengas autorización para reproducir.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
      ]),
    )),
  );
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api});
  final XtreamApi api;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _tab = 0;
  bool _busy = true;
  String? _error;
  List<dynamic> _items = [];
  static const _actions = ['get_live_streams', 'get_vod_streams', 'get_series'];
  static const _titles = ['TV en vivo', 'Películas', 'Series'];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _busy = true; _error = null; });
    try {
      final items = await widget.api.getItems(_actions[_tab]);
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    await _storage.deleteAll();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const ServerSelectionScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 700;
    return Scaffold(
      appBar: AppBar(title: const Text('MASTER PLAYER'), actions: [IconButton(tooltip: 'Desconectar', onPressed: _logout, icon: const Icon(Icons.logout))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('TV en vivo'), icon: Icon(Icons.live_tv)),
            ButtonSegment(value: 1, label: Text('Películas'), icon: Icon(Icons.movie)),
            ButtonSegment(value: 2, label: Text('Series'), icon: Icon(Icons.video_library)),
          ],
          selected: {_tab},
          onSelectionChanged: (v) { setState(() => _tab = v.first); _load(); },
        )),
        Expanded(child: _busy ? const Center(child: CircularProgressIndicator())
          : _error != null ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)))
          : _items.isEmpty ? Center(child: Text('No hay contenido disponible en ${_titles[_tab]}.'))
          : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: wide ? 4 : 2, childAspectRatio: .78, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(_items[index] as Map);
              final name = (item['name'] ?? 'Sin título').toString();
              final image = (item['stream_icon'] ?? item['cover'] ?? '').toString();
              return InkWell(onTap: () {
                if (_tab == 2) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La navegación de temporadas y episodios se añadirá en la siguiente etapa.')));
                  return;
                }
                final url = _tab == 0 ? widget.api.liveUrl(item) : widget.api.movieUrl(item);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(title: name, url: url)));
              }, child: Card(clipBehavior: Clip.antiAlias, color: const Color(0xFF171827),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: image.isNotEmpty ? Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie, size: 42, color: _purple)) : const Icon(Icons.movie, size: 42, color: _purple)),
                  Padding(padding: const EdgeInsets.all(10), child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                ]),
              ));
            },
          )),
      ]),
    );
  }
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.title, required this.url});
  final String title;
  final String url;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final Player _player;
  late final VideoController _videoController;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _videoController = VideoController(_player);
    _player.open(Media(widget.url));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Center(
      child: Video(
        controller: _videoController,
        controls: AdaptiveVideoControls,
      ),
    ),
  );
}
