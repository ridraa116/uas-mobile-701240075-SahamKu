import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/gradient_panel.dart';
import '../widgets/logout_button.dart';
import '../widgets/state_views.dart';
import '../widgets/stock_avatar.dart';
import 'stock_form_screen.dart';

/// Halaman admin (sekuritas): mengelola daftar saham.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _openForm(BuildContext context, [Stock? stock]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StockFormScreen(stock: stock)),
    );
  }

  Future<void> _delete(BuildContext context, Stock stock) async {
    final market = context.read<MarketProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus saham?'),
        content: Text('${stock.code} tidak bisa dibeli lagi oleh user.'),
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
    if (confirmed != true) return;

    try {
      await market.deleteStock(stock.id!);
      messenger.showSnackBar(SnackBar(content: Text('${stock.code} dihapus')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final stocks = market.activeStocks;

    Widget body;
    if (market.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (market.error != null) {
      body = ErrorView(message: market.error!, onRetry: market.loadAll);
    } else if (stocks.isEmpty) {
      body = const EmptyView(message: 'Belum ada saham');
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: stocks.length + 1,
        itemBuilder: (context, i) {
          // Baris pertama berisi ringkasan.
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GradientPanel(
                child: Text(
                  '${stocks.length} saham terdaftar',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }
          final stock = stocks[i - 1];
          return AppCard(
            // Objek saham dikirim ke form untuk diubah.
            onTap: () => _openForm(context, stock),
            child: Row(
              children: [
                StockAvatar(code: stock.code),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${stock.code} - ${rupiah(stock.price)}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(stock.name),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, stock),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Sekuritas'),
        actions: const [LogoutButton()],
      ),
      body: body,
      floatingActionButton: market.isLoading || market.error != null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah saham'),
            ),
    );
  }
}
