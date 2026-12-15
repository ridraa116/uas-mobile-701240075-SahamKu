import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/change_label.dart';
import '../widgets/state_views.dart';
import '../widgets/stock_avatar.dart';
import 'stock_detail_screen.dart';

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
    final result = market.activeStocks
        .where((s) =>
            s.code.toLowerCase().contains(query) || s.name.toLowerCase().contains(query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextFormField(
            initialValue: _query,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari kode atau nama saham',
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: result.isEmpty
              ? const EmptyView(message: 'Saham tidak ditemukan', icon: Icons.search_off)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: result.length,
                  itemBuilder: (context, i) {
                    final stock = result[i];
                    return AppCard(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StockDetailScreen(stockId: stock.id!),
                        ),
                      ),
                      child: Row(
                        children: [
                          StockAvatar(code: stock.code),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(stock.code,
                                    style: Theme.of(context).textTheme.titleMedium),
                                Text(stock.name, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(rupiah(stock.price),
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              ChangeLabel(value: stock.changePercent),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
