import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'xtream_api.dart';

const purple = Color(0xFF9B7BFF);
const bg = Color(0xFF080910);
const panel = Color(0xFF141622);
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
    theme: ThemeData(
      brightness: Brightness.dark, useMaterial3: true,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(backgroundColor: bg, surfaceTintColor: Colors.transparent, elevation: 0),
      cardTheme: const CardThemeData(color: panel, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: purple, width: 1.4)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17)),
    ),
    home: const ServerSelectionScreen());
}

class GlowPanel extends StatelessWidget {
  const GlowPanel({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child; final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding, decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF24213B), Color(0xFF151725), Color(0xFF10121C)]),
      border: Border.all(color: Colors.white.withValues(alpha: .07))),
    child: child);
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
  void _connect(SavedServer s) => Navigator.push(context, MaterialPageRoute(builder: (_) => LoadingScreen(server: s)));
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 76, title: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: purple.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.play_arrow_rounded, color: purple, size: 30)),
        const SizedBox(width: 12), const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('MASTER PLAYER', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
          Text('TU ENTRETENIMIENTO, A TU MANERA', style: TextStyle(fontSize: 9, color: Colors.white54, letterSpacing: 1.1))])]),
        actions: [if (servers.isNotEmpty) IconButton(onPressed: _add, tooltip: 'Agregar servidor', icon: const Icon(Icons.add_circle_outline, color: purple, size: 27)), const SizedBox(width: 8)]),
      body: loading ? const Center(child: CircularProgressIndicator(color: purple)) : Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: ListView(padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 18, vertical: 18), children: [
          GlowPanel(child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('BIENVENIDO A', style: TextStyle(color: purple, letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 11)),
              const SizedBox(height: 7), const Text('Todo tu contenido\\nen un solo lugar.', style: TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10), Text(servers.isEmpty ? 'Agrega tu servidor para comenzar a disfrutar.' : 'Elige un servidor y continúa disfrutando.', style: const TextStyle(color: Colors.white60, height: 1.4)),
              const SizedBox(height: 18), FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: Text(servers.isEmpty ? 'Agregar servidor' : 'Añadir otro servidor'))])),
            if (wide) const SizedBox(width: 20),
            if (wide) Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: purple.withValues(alpha: .12), boxShadow: [BoxShadow(color: purple.withValues(alpha: .12), blurRadius: 45)]), child: const Icon(Icons.live_tv_rounded, color: purple, size: 65))
          ])),
          const SizedBox(height: 28),
          Row(children: [const Expanded(child: Text('Mis servidores', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))), if (servers.isNotEmpty) Text(servers.length.toString() + ' guardados', style: const TextStyle(color: Colors.white54, fontSize: 12))]),
          const SizedBox(height: 13),
          if (servers.isEmpty) Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)), child: const Column(children: [
            Icon(Icons.dns_outlined, color: Colors.white38, size: 42), SizedBox(height: 10),
            Text('Todavía no tienes servidores', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 5), Text('Tus conexiones se guardarán de forma segura en este dispositivo.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12))]))
          else GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: wide ? 2 : 1, mainAxisExtent: 104, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: servers.length, itemBuilder: (context, i) {
              final s = servers[i];
              return Material(color: panel, borderRadius: BorderRadius.circular(19), child: InkWell(borderRadius: BorderRadius.circular(19), onTap: () => _connect(s), child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: Colors.white10)),
                child: Row(children: [
                  Container(width: 49, height: 49, decoration: BoxDecoration(color: purple.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.dns_rounded, color: purple)),
                  const SizedBox(width: 13), Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4), Text(s.url, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 11))])),
                  IconButton(tooltip: 'Eliminar', onPressed: () => _remove(s), icon: const Icon(Icons.more_vert, color: Colors.white54)),
                  const Icon(Icons.play_circle_fill_rounded, color: purple, size: 29)
                ]))));
            }),
          const SizedBox(height: 28), const Center(child: Text('MASTER PLAYER  •  HECHO PARA DISFRUTAR', style: TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 1.2)))
        ]))));
  }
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
    if (parsed == null || parsed.host.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La URL no es válida.'))); return; }
    Navigator.pop(context, SavedServer(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name.text.trim(), url: address, username: username.text.trim(), password: password.text));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Nuevo servidor')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Form(key: form, child: ListView(padding: const EdgeInsets.all(22), children: [
      const SizedBox(height: 8), const Icon(Icons.add_link_rounded, size: 54, color: purple),
      const SizedBox(height: 15), const Text('Conecta tu contenido', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
      const SizedBox(height: 8), const Text('Introduce los datos Xtream Codes de tu proveedor.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 27),
      TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nombre del servidor', prefixIcon: Icon(Icons.dns_outlined), hintText: 'Mi IPTV'), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'URL del servidor', prefixIcon: Icon(Icons.language), hintText: 'http://ejemplo.com:8080'), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: username, decoration: const InputDecoration(labelText: 'Usuario', prefixIcon: Icon(Icons.person_outline)), validator: requiredField),
      const SizedBox(height: 14), TextFormField(controller: password, obscureText: hidePassword, decoration: InputDecoration(labelText: 'Contraseña', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => hidePassword = !hidePassword), icon: Icon(hidePassword ? Icons.visibility : Icons.visibility_off))), validator: requiredField),
      const SizedBox(height: 12), const Text('Tus datos se guardan de forma segura en este dispositivo.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      const SizedBox(height: 24), SizedBox(height: 52, child: FilledButton.icon(onPressed: save, icon: const Icon(Icons.check_circle_outline), label: const Text('Guardar y continuar')))
    ])))));
  }
}

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.server});
  final SavedServer server;
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}
class _LoadingScreenState extends State<LoadingScreen> {
  String status = 'Conectando con tu servidor…'; String? error;
  @override
  void initState() { super.initState(); connect(); }
  Future<void> connect() async {
    final api = XtreamApi(widget.server);
    try {
      await api.authenticate();
      if (!mounted) return;
      setState(() => status = 'Preparando tu catálogo…');
      final items = await api.getItems('live');
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CatalogScreen(api: api, initialItems: items, serverName: widget.server.name)));
    } catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 88, height: 88, decoration: BoxDecoration(color: purple.withValues(alpha: .13), shape: BoxShape.circle), child: const Icon(Icons.play_arrow_rounded, size: 56, color: purple)),
    const SizedBox(height: 22), const Text('MASTER PLAYER', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
    const SizedBox(height: 8), Text(widget.server.name, style: const TextStyle(color: Colors.white54)),
    const SizedBox(height: 28),
    if (error == null) ...[const CircularProgressIndicator(color: purple), const SizedBox(height: 17), Text(status, textAlign: TextAlign.center)]
    else ...[Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)), const SizedBox(height: 20),
      FilledButton(onPressed: () { setState(() { error = null; status = 'Conectando con tu servidor…'; }); connect(); }, child: const Text('Reintentar')),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Volver'))]
  ]))));
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api, required this.initialItems, required this.serverName});
  final XtreamApi api; final List<dynamic> initialItems; final String serverName;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen> {
  int tab = 0; bool busy = false; String? error; String search = ''; late List<dynamic> items;
  static const types = ['live', 'movies', 'series'];
  static const titles = ['TV en vivo', 'Películas', 'Series'];
  final searchController = TextEditingController();
  @override
  void initState() { super.initState(); items = widget.initialItems; }
  @override
  void dispose() { searchController.dispose(); super.dispose(); }
  Future<void> load() async {
    setState(() { busy = true; error = null; });
    try { final result = await widget.api.getItems(types[tab]); if (mounted) setState(() => items = result); }
    catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => busy = false); }
  }
  void changeTab(int value) {
    if (value == tab) return;
    setState(() { tab = value; items = []; search = ''; searchController.clear(); });
    load();
  }
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    final filtered = items.where((entry) {
      final item = Map<String, dynamic>.from(entry as Map);
      return (item['name'] ?? item['title'] ?? '').toString().toLowerCase().contains(search.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(toolbarHeight: 72, title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('MASTER PLAYER', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        Text(widget.serverName, style: const TextStyle(fontSize: 11, color: Colors.white54, fontWeight: FontWeight.normal))]),
        actions: [
          IconButton(tooltip: 'Actualizar', onPressed: busy ? null : load, icon: const Icon(Icons.refresh_rounded)),
          PopupMenuButton<String>(tooltip: 'Opciones', onSelected: (v) {
            if (v == 'servers') Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ServerSelectionScreen()), (_) => false);
          }, itemBuilder: (_) => const [PopupMenuItem(value: 'servers', child: Row(children: [Icon(Icons.dns_outlined), SizedBox(width: 10), Text('Cambiar servidor')]))]),
          const SizedBox(width: 6)]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 5, 16, 15), child: Container(
          padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            _tabButton(0, Icons.live_tv_rounded, 'EN VIVO'),
            _tabButton(1, Icons.movie_outlined, 'PELÍCULAS'),
            _tabButton(2, Icons.video_library_outlined, 'SERIES')
          ]))),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 15), child: TextField(
          controller: searchController, onChanged: (v) => setState(() => search = v),
          decoration: InputDecoration(hintText: 'Buscar en ' + titles[tab].toLowerCase() + '...', prefixIcon: const Icon(Icons.search), suffixIcon: search.isNotEmpty ? IconButton(onPressed: () { searchController.clear(); setState(() => search = ''); }, icon: const Icon(Icons.close)) : null))),
        Expanded(child: busy ? const Center(child: CircularProgressIndicator(color: purple))
          : error != null ? _message(Icons.cloud_off_rounded, 'No se pudo cargar el contenido', error!, onRetry: load)
          : filtered.isEmpty ? _message(Icons.search_off_rounded, search.isEmpty ? 'Sin contenido disponible' : 'No encontramos resultados', search.isEmpty ? 'Este servidor no devolvió elementos en esta sección.' : 'Prueba con otro nombre.')
          : GridView.builder(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: wide ? 5 : 2, childAspectRatio: .68, crossAxisSpacing: 13, mainAxisSpacing: 15),
            itemCount: filtered.length, itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(filtered[index] as Map);
              final itemName = (item['name'] ?? 'Sin título').toString();
              final image = (item['stream_icon'] ?? item['cover'] ?? item['cover_big'] ?? '').toString();
              return _ContentCard(name: itemName, image: image, live: tab == 0, onTap: () {
                if (tab == 2) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La reproducción de episodios de series se habilitará en una próxima actualización.'))); return; }
                final streamUrl = tab == 0 ? widget.api.liveUrl(item) : widget.api.movieUrl(item);
                Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen(title: itemName, url: streamUrl)));
              });
            }))
      ]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF10121C), indicatorColor: purple.withValues(alpha: .18),
        selectedIndex: tab, onDestinationSelected: changeTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.live_tv_outlined), selectedIcon: Icon(Icons.live_tv), label: 'En vivo'),
          NavigationDestination(icon: Icon(Icons.movie_outlined), selectedIcon: Icon(Icons.movie), label: 'Películas'),
          NavigationDestination(icon: Icon(Icons.video_library_outlined), selectedIcon: Icon(Icons.video_library), label: 'Series')
        ]),
    );
  }
  Widget _tabButton(int value, IconData icon, String label) => Expanded(child: InkWell(
    borderRadius: BorderRadius.circular(12), onTap: () => changeTab(value),
    child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
      decoration: BoxDecoration(color: tab == value ? purple.withValues(alpha: .19) : Colors.transparent, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [Icon(icon, size: 19, color: tab == value ? purple : Colors.white54), const SizedBox(height: 5),
        Text(label, maxLines: 1, style: TextStyle(fontSize: 9, letterSpacing: .6, fontWeight: FontWeight.bold, color: tab == value ? Colors.white : Colors.white54))]))));
  Widget _message(IconData icon, String title, String subtitle, {VoidCallback? onRetry}) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 52, color: Colors.white30), const SizedBox(height: 15), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
    const SizedBox(height: 7), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
    if (onRetry != null) ...[const SizedBox(height: 18), OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Intentar de nuevo'))]
  ])));
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.name, required this.image, required this.live, required this.onTap});
  final String name, image; final bool live; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: panel, borderRadius: BorderRadius.circular(17), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Expanded(child: Stack(fit: StackFit.expand, children: [
      if (image.isNotEmpty) Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder())
      else _placeholder(),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0x55000000)], stops: [.45, 1]))),
      Positioned(left: 9, top: 9, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: live ? const Color(0xFFE54862) : Colors.black.withValues(alpha: .6), borderRadius: BorderRadius.circular(7)), child: Text(live ? 'EN VIVO' : 'VER', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7)))),
      const Center(child: Icon(Icons.play_circle_fill_rounded, size: 42, color: Colors.white70))
    ])),
    Padding(padding: const EdgeInsets.fromLTRB(10, 10, 10, 12), child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, height: 1.25)))
  ])));
  Widget _placeholder() => Container(color: const Color(0xFF202236), child: const Center(child: Icon(Icons.movie_creation_outlined, size: 42, color: purple)));
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.title, required this.url});
  final String title, url;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final Player player;
  late final VideoController controller;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    player = Player();
    controller = VideoController(player);
    player.open(Media(widget.url)).catchError((_) { if (mounted) setState(() => failed = true); });
  }
  @override
  void dispose() { player.dispose(); super.dispose(); }
  Future<void> retry() async {
    setState(() => failed = false);
    try { await player.open(Media(widget.url)); }
    catch (_) { if (mounted) setState(() => failed = true); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: const Color(0xFF090A10), titleSpacing: 4,
      leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
      title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      actions: [IconButton(tooltip: 'Reintentar reproducción', onPressed: retry, icon: const Icon(Icons.refresh_rounded)), const SizedBox(width: 6)]),
    body: Column(children: [
      Expanded(child: Center(child: AspectRatio(aspectRatio: 16 / 9, child: Stack(fit: StackFit.expand, children: [
        Video(controller: controller, controls: AdaptiveVideoControls),
        if (failed) Container(color: Colors.black87, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.signal_wifi_connected_no_internet_4_rounded, size: 42, color: Colors.white54),
          const SizedBox(height: 12), const Text('No se pudo iniciar la reproducción'),
          const SizedBox(height: 12), FilledButton.icon(onPressed: retry, icon: const Icon(Icons.refresh), label: const Text('Reintentar'))
        ]))
      ])))),
      Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(20, 17, 20, 22), color: const Color(0xFF0D0F18), child: SafeArea(top: false, child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: purple.withValues(alpha: .15), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.play_arrow_rounded, color: purple)),
        const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MASTER PLAYER', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1, fontSize: 12)),
          SizedBox(height: 3), Text('Reproductor multimedia', style: TextStyle(color: Colors.white54, fontSize: 11))])),
        IconButton(tooltip: 'Pantalla completa', onPressed: () async {
          await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para salir de pantalla completa, vuelve a mostrar los controles del sistema.'), duration: Duration(seconds: 2)));
        }, icon: const Icon(Icons.fullscreen_rounded, color: Colors.white70))
      ])))
    ]),
  );
}
