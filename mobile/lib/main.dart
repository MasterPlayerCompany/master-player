import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'xtream_api.dart';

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
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoadingScreen()));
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
                    Text('Selecciona para cargar el contenido', style: TextStyle(color: Colors.white60)),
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

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String _status = 'Conectando con el servidor…';
  String? _error;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    final api = XtreamApi();
    try {
      await api.authenticate();
      if (!mounted) return;
      setState(() => _status = 'Cargando canales y preparando el catálogo…');
      final items = await api.getItems('live');
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => CatalogScreen(api: api, initialItems: items),
      ));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.play_circle_fill_rounded, size: 72, color: _purple),
        const SizedBox(height: 22),
        const Text('MASTER PLAYER', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 28),
        if (_error == null) ...[
          const CircularProgressIndicator(color: _purple),
          const SizedBox(height: 18),
          Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          const Text('Estamos preparando tu entretenimiento', style: TextStyle(color: Colors.white38, fontSize: 12)),
        ] else ...[
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
          const SizedBox(height: 20),
          FilledButton(onPressed: () {
            setState(() { _error = null; _status = 'Conectando con el servidor…'; });
            _connect();
          }, child: const Text('Reintentar')),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Volver a servidores')),
        ],
      ]),
    )),
  );
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api, required this.initialItems});
  final XtreamApi api;
  final List<dynamic> initialItems;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _tab = 0;
  bool _busy = false;
  String? _error;
  late List<dynamic> _items;
  static const _types = ['live', 'movies', 'series'];
  static const _titles = ['TV en vivo', 'Películas', 'Series'];

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems;
  }

  Future<void> _load() async {
    setState(() { _busy = true; _error = null; });
    try {
      final items = await widget.api.getItems(_types[_tab]);
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 700;
    return Scaffold(
      appBar: AppBar(title: const Text('MASTER PLAYER'), actions: [
        IconButton(tooltip: 'Cambiar de servidor', onPressed: () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ServerSelectionScreen()), (_) => false,
        ), icon: const Icon(Icons.dns_outlined)),
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('TV en vivo'), icon: Icon(Icons.live_tv)),
            ButtonSegment(value: 1, label: Text('Películas'), icon: Icon(Icons.movie)),
            ButtonSegment(value: 2, label: Text('Series'), icon: Icon(Icons.video_library)),
          ],
          selected: {_tab},
          onSelectionChanged: (v) { setState(() { _tab = v.first; _items = []; }); _load(); },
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
              final image = (item['stream_icon'] ?? '').toString();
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
    body: Center(child: Video(controller: _videoController, controls: AdaptiveVideoControls)),
  );
}
