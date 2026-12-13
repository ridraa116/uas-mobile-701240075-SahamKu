import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trade.dart';
import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../widgets/state_views.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trades = context.watch<MarketProvider>().trades;
    if (trades.isEmpty) {
      return const EmptyView(message: 'Belum ada transaksi', icon: Icons.receipt_long);
    }
    return ListView.separated(
      itemCount: trades.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final trade = trades[i];
        final isBuy = trade.type == TradeType.buy;
        return ListTile(
          leading: Icon(
            isBuy ? Icons.arrow_downward : Icons.arrow_upward,
            color: isBuy ? Colors.blue : Colors.orange,
          ),
          title: Text('${isBuy ? 'Beli' : 'Jual'} ${trade.code} - ${trade.lots} lot'),
          subtitle: Text('${rupiah(trade.price)} | ${dateTimeText(trade.createdAt)}'),
          trailing: Text(rupiah(trade.total)),
        );
      },
    );
  }
}
