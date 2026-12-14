import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/market_provider.dart';
import 'screens/admin_home_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/stock_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(AuthService())..loadSession(),
      child: const SahamKuApp(),
    ),
  );
}

class SahamKuApp extends StatelessWidget {
  const SahamKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    final Widget home;
    if (auth.isLoading) {
      home = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (user == null) {
      home = const LoginScreen();
    } else if (user.isAdmin) {
      home = const AdminHomeScreen();
    } else {
      home = const HomeShell();
    }

    final app = MaterialApp(
      // Key berubah saat login/logout sehingga tumpukan halaman diulang.
      key: ValueKey(user?.id),
      title: 'SahamKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
      ),
      home: home,
    );

    if (user == null) return app;

    // Saham diambil dari server; portofolio tiap akun disimpan di HP.
    return ChangeNotifierProvider(
      key: ValueKey(user.id),
      create: (_) => MarketProvider(
        DatabaseService(user.id),
        StockService(user.token),
        isAdmin: user.isAdmin,
      )..loadAll(),
      child: app,
    );
  }
}
