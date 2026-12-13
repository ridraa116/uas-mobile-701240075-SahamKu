import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/market_provider.dart';
import 'screens/home_shell.dart';
import 'services/database_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SahamKuApp());
}

class SahamKuApp extends StatelessWidget {
  const SahamKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider diletakkan di atas MaterialApp agar bisa dipakai semua halaman.
    return ChangeNotifierProvider(
      create: (_) => MarketProvider(DatabaseService())..loadAll(),
      child: MaterialApp(
        title: 'SahamKu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        ),
        home: const HomeShell(),
      ),
    );
  }
}
