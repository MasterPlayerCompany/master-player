import 'package:flutter/material.dart';

void main() {
  runApp(const MasterPlayerApp());
}

class MasterPlayerApp extends StatelessWidget {
  const MasterPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Master Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA78BFA),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF080910),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 800;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MASTER PLAYER',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.4)),
        actions: [
          if (isWide)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Center(child: Text('INICIO     PELÍCULAS     SERIES     TV EN VIVO')),
            ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle_outlined)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 36 : 20,
              vertical: 28,
            ),
            children: [
              Container(
                padding: EdgeInsets.all(isWide ? 48 : 28),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF39265F), Color(0xFF151326), Color(0xFF10121D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TU ENTRETENIMIENTO COMIENZA AQUÍ',
                        style: TextStyle(color: Color(0xFFC4B5FD), letterSpacing: 2)),
                    const SizedBox(height: 20),
                    Text(
                      'Todo lo que te gusta,\nen un solo lugar.',
                      style: (isWide
                              ? Theme.of(context).textTheme.displayMedium
                              : Theme.of(context).textTheme.headlineMedium)
                          ?.copyWith(fontWeight: FontWeight.bold, height: 1.12),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Películas, series y televisión en vivo con Master Player.',
                      style: TextStyle(color: Color(0xFFB8B5C8), fontSize: 16),
                    ),
                    const SizedBox(height: 26),
                    FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Explorar contenido'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 34),
              Text('Descubre Master Player',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: isWide ? 3 : (width > 520 ? 2 : 1),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: isWide ? 1.7 : 2.2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _CategoryCard(title: 'Películas', subtitle: 'Historias para disfrutar', icon: Icons.movie_outlined),
                  _CategoryCard(title: 'Series', subtitle: 'Tus episodios favoritos', icon: Icons.live_tv_outlined),
                  _CategoryCard(title: 'TV en vivo', subtitle: 'Canales en directo', icon: Icons.satellite_alt_outlined),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Versión inicial de la aplicación. El catálogo, las cuentas y la reproducción se conectarán en las siguientes etapas.',
                style: TextStyle(color: Color(0xFF858397), height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF151622),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFB9A2FF), size: 30),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Color(0xFFAAA8B9))),
          ],
        ),
      ),
    );
  }
}
