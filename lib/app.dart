import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/kos_repository.dart';
import 'providers/kos_list_provider.dart';
import 'screens/publik/daftar_kos_screen.dart';

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    required this.configured,
    this.kosRepository,
    super.key,
  });

  final bool configured;
  final KosRepository? kosRepository;

  @override
  Widget build(BuildContext context) {
    if (!configured) {
      return MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const _MissingConfigScreen(),
      );
    }

    final repo = kosRepository ?? SupabaseKosRepository();

    return MultiProvider(
      providers: [
        Provider<KosRepository>.value(value: repo),
        ChangeNotifierProvider<KosListProvider>(
          create: (_) => KosListProvider(repo),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const DaftarKosScreen(),
      ),
    );
  }
}

class _MissingConfigScreen extends StatelessWidget {
  const _MissingConfigScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KosFinder')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_outlined, size: 48),
              SizedBox(height: 16),
              Text(
                'Konfigurasi belum diisi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Jalankan aplikasi dengan --dart-define=SUPABASE_URL=... '
                'dan --dart-define=SUPABASE_ANON_KEY=...',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
