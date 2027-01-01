import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'xtream_api.dart';

const purple = Color(0xFFA78BFA);
const secureStore = FlutterSecureStorage();
const serversKey = 'master_player_servers_v1';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const MasterPlayerApp());
}

class SavedServer {
  const SavedServer({required this.id, required this.name, required this.url, required this.username, required this.password});
  final String id, name, url, username, password;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url, 'username': username, 'password': password};
  factory SavedServer.fromJson(Map<String, dynamic> j) => SavedServer(
    id: j['id'].toString(), name: j['name'].toString(), url: j['url'].toString(),
    username: j['username'].toString(), password: j['password'].toString());
}

class MasterPlayerApp extends StatelessWidget {
  const MasterPlayerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Master Player', debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF080910), useMaterial3: true),
    home: const ServerSelectionScreen());
}

class ServerSelectionScreen extends StatefulWidget {
  const ServerSelectionScreen({super.key});
  @override
  State<ServerSelectionScreen> createState() => _ServerSelectionScreenState();
}
class _ServerSelectionScreenState extends State<ServerSelectionScreen> {
  List<SavedServer> servers = [];
  bool loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final raw = await secureStore.read(key: serversKey);
      final list = raw == null ? <SavedServer>[] : (jsonDecode(raw) as List).map((e) => SavedServer.fromJson(Map<String, dynamic>.from(e))).toList();
      if (mounted) setState(() { servers = list; loading = false; });
    } catch (_) { if (mounted) setState(() => loading = false); }
  }
  Future<void> _save(List<SavedServer> list) async {
    await secureStore.write(key: serversKey, value: jsonEncode(list.map((e) => e.toJson()).toList()));
    if (mounted) setState(() => servers = list);
  }
  Future<void> _add() async {
    final result = await Navigator.push<SavedServer>(context, MaterialPageRoute(builder: (_) => const AddServerScreen()));
    if (result != null) await _save([...servers, result]);
  }
  Future<void> _remove(SavedServer server) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Eliminar servidor'), content: Text('¿Eliminar "' + server.name + '"?'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar'))]));
    if (ok == true) await _save(servers.where((s) => s.id != server.id).toList());
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MASTER PLAYER')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650), child:
      loading ? const CircularProgressIndicator() : servers.isEmpty
      ? Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.live_tv_rounded, size: 76, color: purple), const SizedBox(height: 18),
          const Text('Bienvenido a Master Player', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 10), const Text('Agrega tu primer servidor IPTV para comenzar.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 26), FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Agregar mi primer servidor'))]))
      : ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Tus servidores', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6), const Text('Selecciona uno para conectarte.', style: TextStyle(color: Colors.white60)), const SizedBox(height: 18),
          ...servers.map((s) => Card(color: const Color(0xFF171827), child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0x33A78BFA), child: Icon(Icons.dns_rounded, color: purple)),
            title: Text(s.name), subtitle: Text(s.url, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: PopupMenuButton<String>(onSelected: (v) { if (v == 'delete') _remove(s); }, itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Eliminar'))]),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoadingScreen(server: s)))))),
          const SizedBox(height: 12), OutlinedButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Agregar otro servidor'))]))));
}

class AddServerScreen extends StatefulWidget {
  const AddServerScreen({super.key});
  @override
  State<AddServerScreen> createState() => _AddServerScreenState();
}
class _AddServerScreenState extends State<AddServerScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), url = TextEditingController(), username = TextEditingController(), password = TextEditingController();
  bool hidePassword = true;
  @override
  void dispose() { name.dispose(); url.dispose(); username.dispose(); password.dispose(); super.dispose(); }
  String? requiredField(String? v) => v == null || v.trim().isEmpty ? 'Este campo es obligatorio' : null;
  void save() {
    if (!form.currentState!.validate()) return;
    var address = url.text.trim().replaceAll(RegExp(r'/+$'), '');
    if (!address.startsWith('http://') && !address.startsWith('https://')) address = 'http://' + address;
    final parsed = Uri.tryParse(address);
    if (parsed == null || parsed.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La URL no es válida.'))); return;
    }
    Navigator.pop(context, SavedServer(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name.text.trim(), url: address, username: username.text.trim(), password: password.text));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Agregar servidor')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Form(key: form, child: ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.add_link_rounded, size: 54, color: purple), const SizedBox(height: 12),
      const Text('Datos de conexión IPTV', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
      const SizedBox(height: 8), const Text('Introduce los datos Xtream Codes de tu proveedor.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 24),
      TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nombre del servidor', hintText: 'Mi IPTV', border: OutlineInputBorder()), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'URL del servidor', hintText: 'http://ejemplo.com:8080', border: OutlineInputBorder()), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: username, decoration: const InputDecoration(labelText: 'Usuario', border: OutlineInputBorder()), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: password, obscureText: hidePassword, decoration: InputDecoration(labelText: 'Contraseña', border: const OutlineInputBorder(), suffixIcon: IconButton(onPressed: () => setState(() => hidePassword = !hidePassword), icon: Icon(hidePassword ? Icons.visibility : Icons.visibility_off))), validator: requiredField),
      const SizedBox(height: 22), FilledButton.icon(onPressed: save, icon: const Icon(Icons.save), label: const Text('Guardar servidor'))])))));
}

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.server});
  final SavedServer server;
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}
class _LoadingScreenState extends State<LoadingScreen> {
  String status = 'Conectando con el servidor…';
  String? error;
  @override
  void initState() { super.initState(); connect(); }
  Future<void> connect() async {
    final api = XtreamApi(widget.server);
    try {
      await api.authenticate();
      if (!mounted) return;
      setState(() => status = 'Cargando canales y preparando el catálogo…');
      final items = await api.getItems('live');
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CatalogScreen(api: api, initialItems: items, serverName: widget.server.name)));
    } catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.play_circle_fill_rounded, size: 72, color: purple), const SizedBox(height: 22),
    const Text('MASTER PLAYER', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, letterSpacing: 2)), const SizedBox(height: 28),
    if (error == null) ...[const CircularProgressIndicator(color: purple), const SizedBox(height: 18), Text(status, textAlign: TextAlign.center)]
    else ...[Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)), const SizedBox(height: 20),
      FilledButton(onPressed: () { setState(() { error = null; status = 'Conectando con el servidor…'; }); connect(); }, child: const Text('Reintentar')),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Volver a servidores'))]]))));
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api, required this.initialItems, required this.serverName});
  final XtreamApi api; final List<dynamic> initialItems; final String serverName;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen> {
  int tab = 0; bool busy = false; String? error; late List<dynamic> items;
  static const types = ['live', 'movies', 'series']; static const titles = ['TV en vivo', 'Películas', 'Series'];
  @override
  void initState() { super.initState(); items = widget.initialItems; }
  Future<void> load() async {
    setState(() { busy = true; error = null; });
    try { final result = await widget.api.getItems(types[tab]); if (mounted) setState(() => items = result); }
    catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 700;
    return Scaffold(appBar: AppBar(title: Text(widget.serverName), actions: [
      IconButton(tooltip: 'Cambiar de servidor', onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ServerSelectionScreen()), (_) => false), icon: const Icon(Icons.dns_outlined))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: SegmentedButton<int>(
          segments: const [ButtonSegment(value: 0, label: Text('TV en vivo'), icon: Icon(Icons.live_tv)), ButtonSegment(value: 1, label: Text('Películas'), icon: Icon(Icons.movie)), ButtonSegment(value: 2, label: Text('Series'), icon: Icon(Icons.video_library))],
          selected: {tab}, onSelectionChanged: (v) { setState(() { tab = v.first; items = []; }); load(); })),
        Expanded(child: busy ? const Center(child: CircularProgressIndicator())
          : error != null ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)))
          : items.isEmpty ? Center(child: Text('No hay contenido disponible en ' + titles[tab] + '.'))
          : GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: wide ? 4 : 2, childAspectRatio: .78, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: items.length, itemBuilder: (context, index) {
            final item = Map<String, dynamic>.from(items[index] as Map);
            final itemName = (item['name'] ?? 'Sin título').toString(), image = (item['stream_icon'] ?? '').toString();
            return InkWell(onTap: () {
              if (tab == 2) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La reproducción de episodios de series se añadirá en la siguiente etapa.'))); return; }
              final streamUrl = tab == 0 ? widget.api.liveUrl(item) : widget.api.movieUrl(item);
              Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen(title: itemName, url: streamUrl)));
            }, child: Card(clipBehavior: Clip.antiAlias, color: const Color(0xFF171827), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: image.isNotEmpty ? Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie, size: 42, color: purple)) : const Icon(Icons.movie, size: 42, color: purple)),
              Padding(padding: const EdgeInsets.all(10), child: Text(itemName, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)))])));
          })),
      ]));
  }
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.title, required this.url});
  final String title, url;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final Player player; late final VideoController controller;
  @override
  void initState() { super.initState(); player = Player(); controller = VideoController(player); player.open(Media(widget.url)); }
  @override
  void dispose() { player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.title)), body: Center(child: Video(controller: controller, controls: AdaptiveVideoControls)));
}
