import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock.dart';
import '../models/trade.dart';
import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/change_label.dart';
import '../widgets/state_views.dart';
import 'stock_form_screen.dart';
import 'trade_screen.dart';

class StockDetailScreen extends StatelessWidget {
  const StockDetailScreen({super.key, required this.stockId});

  final int stockId;

  Future<void> _delete(BuildContext context, Stock stock) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus saham?'),
        content: Text('${stock.code} akan dihapus dari daftar pasar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<MarketProvider>().deleteStock(stock.id!);
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text('${stock.code} dihapus')));
    } on StateError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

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
      appBar: AppBar(
        title: Text(stock.code),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StockFormScreen(stock: stock)),
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete),
            onPressed: () => _delete(context, stock),
          ),
        ],
      ),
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
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _openTrade(context, TradeType.buy),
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
