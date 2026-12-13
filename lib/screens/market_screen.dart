import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/change_label.dart';
import '../widgets/state_views.dart';
import 'stock_detail_screen.dart';
import 'stock_form_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final query = _query.toLowerCase();
    final result = market.stocks
        .where((s) =>
            s.code.toLowerCase().contains(query) || s.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StockFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah saham'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextFormField(
              initialValue: _query,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari kode atau nama saham',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: result.isEmpty
                ? const EmptyView(message: 'Saham tidak ditemukan', icon: Icons.search_off)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: result.length,
                    itemBuilder: (context, i) {
                      final stock = result[i];
                      return ListTile(
                        leading: CircleAvatar(child: Text(stock.code.substring(0, 1))),
                        title: Text(stock.code),
                        subtitle: Text(stock.name),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(rupiah(stock.price)),
                            ChangeLabel(value: stock.changePercent),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StockDetailScreen(stockId: stock.id!),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
