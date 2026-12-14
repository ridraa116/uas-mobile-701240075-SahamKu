import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/market_provider.dart';
import '../widgets/logout_button.dart';
import '../widgets/state_views.dart';
import 'history_screen.dart';
import 'market_screen.dart';
import 'portfolio_screen.dart';

/// Kerangka utama dengan navigasi bawah.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['Portofolio', 'Pasar Saham', 'Riwayat Transaksi'];
  static const _pages = [PortfolioScreen(), MarketScreen(), HistoryScreen()];

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();

    Widget body;
    if (market.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (market.error != null) {
      body = ErrorView(message: market.error!, onRetry: market.loadAll);
    } else {
      body = _pages[_index];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: const [LogoutButton()],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pie_chart_outline), label: 'Portofolio'),
          NavigationDestination(icon: Icon(Icons.candlestick_chart), label: 'Pasar'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}
