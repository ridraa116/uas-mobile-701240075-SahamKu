import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../utils/trade_logic.dart';
import '../widgets/state_views.dart';
import 'stock_detail_screen.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final theme = Theme.of(context);
    final value = market.portfolioValue;
    final gain = market.profitLoss;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total aset'),
                Text(rupiah(market.balance + value), style: theme.textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text('Saldo tunai: ${rupiah(market.balance)}'),
                Text('Nilai saham: ${rupiah(value)}'),
                Text('Untung/rugi: ${rupiah(gain)}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Saham dimiliki', style: theme.textTheme.titleMedium),
        if (market.holdings.isEmpty)
          const EmptyView(message: 'Belum ada saham.\nBeli saham dari menu Pasar.'),
        for (final holding in market.holdings)
          if (market.stockById(holding.stockId) case final stock?)
            Card(
              child: InkWell(
                // Mengirim id saham ke halaman detail.
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => StockDetailScreen(stockId: stock.id!)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${stock.code} - ${holding.lots} lot',
                          style: theme.textTheme.titleMedium),
                      if (!stock.isActive) const Text('Sudah tidak dijual, hanya bisa dilepas'),
                      Text('Harga rata-rata ${rupiah(holding.averagePrice)}'),
                      Text('Nilai ${rupiah(tradeTotal(stock.price, holding.lots))}'),
                      const SizedBox(height: 8),
                      // Grafik sederhana: porsi saham ini dalam portofolio.
                      LinearProgressIndicator(
                        value: value == 0 ? 0 : tradeTotal(stock.price, holding.lots) / value,
                        minHeight: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
