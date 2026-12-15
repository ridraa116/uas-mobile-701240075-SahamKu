import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/market_provider.dart';
import 'screens/admin_home_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = DatabaseService();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(AuthService(database))..loadSession(),
      child: SahamKuApp(database: database),
    ),
  );
}

class SahamKuApp extends StatelessWidget {
  const SahamKuApp({super.key, required this.database});

  final DatabaseService database;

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
      theme: buildAppTheme(),
      home: home,
    );

    if (user == null) return app;

    return ChangeNotifierProvider(
      key: ValueKey(user.id),
      create: (_) => MarketProvider(database, user.id, isAdmin: user.isAdmin)..loadAll(),
      child: app,
    );
  }
}
