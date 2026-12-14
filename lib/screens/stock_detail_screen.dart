import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trade.dart';
import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/change_label.dart';
import '../widgets/state_views.dart';
import 'trade_screen.dart';

class StockDetailScreen extends StatelessWidget {
  const StockDetailScreen({super.key, required this.stockId});

  final int stockId;

  void _openTrade(BuildContext context, TradeType type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TradeScreen(stockId: stockId, type: type)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final stock = market.stockById(stockId);
    if (stock == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(message: 'Saham sudah tidak tersedia'),
      );
    }
    final owned = market.holdingFor(stockId)?.lots ?? 0;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(stock.code)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(stock.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(rupiah(stock.price), style: theme.textTheme.displaySmall),
          ChangeLabel(value: stock.changePercent),
          const SizedBox(height: 8),
          Text('Harga sebelumnya: ${rupiah(stock.previousPrice)}'),
          Text('Dimiliki: $owned lot (1 lot = 100 lembar)'),
          if (!stock.isActive)
            const Text('Saham ini sudah dihapus sekuritas. Hanya bisa dijual.'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: stock.isActive ? () => _openTrade(context, TradeType.buy) : null,
            child: const Text('Beli'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: owned == 0 ? null : () => _openTrade(context, TradeType.sell),
            child: const Text('Jual'),
          ),
        ],
      ),
    );
  }
}
