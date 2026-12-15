import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trade.dart';
import '../providers/market_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trades = context.watch<MarketProvider>().trades;
    if (trades.isEmpty) {
      return const EmptyView(message: 'Belum ada transaksi', icon: Icons.receipt_long);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trades.length,
      itemBuilder: (context, i) {
        final trade = trades[i];
        final isBuy = trade.type == TradeType.buy;
        return AppCard(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.soft,
                child: Icon(
                  isBuy ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isBuy ? AppColors.primary : AppColors.up,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${isBuy ? 'Beli' : 'Jual'} ${trade.code} - ${trade.lots} lot',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${rupiah(trade.price)} | ${dateTimeText(trade.createdAt)}'),
                  ],
                ),
              ),
              Text(rupiah(trade.total)),
            ],
          ),
        );
      },
    );
  }
}
