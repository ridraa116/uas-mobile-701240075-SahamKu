import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/market_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/trade_logic.dart';
import '../widgets/app_card.dart';
import '../widgets/gradient_panel.dart';
import '../widgets/state_views.dart';
import '../widgets/stock_avatar.dart';
import 'stock_detail_screen.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final name = context.watch<AuthProvider>().user?.name ?? '';
    final theme = Theme.of(context);
    final value = market.portfolioValue;
    final gain = market.profitLoss;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GradientPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, $name'),
              const SizedBox(height: 14),
              const Text('Total aset'),
              Text(
                rupiah(market.balance + value),
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 28),
              _row('Saldo tunai', rupiah(market.balance)),
              _row('Nilai saham', rupiah(value)),
              _row('Untung/rugi', rupiah(gain)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Saham dimiliki', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        if (market.holdings.isEmpty)
          const EmptyView(message: 'Belum ada saham.\nBeli saham dari menu Pasar.'),
        for (final holding in market.holdings)
          if (market.stockById(holding.stockId) case final stock?)
            AppCard(
              // Mengirim id saham ke halaman detail.
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StockDetailScreen(stockId: stock.id!)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      StockAvatar(code: stock.code),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(stock.code, style: theme.textTheme.titleMedium),
                            Text('${holding.lots} lot @ ${rupiah(holding.averagePrice)}'),
                            if (!stock.isActive) const Text('Sudah tidak dijual'),
                          ],
                        ),
                      ),
                      Text(rupiah(tradeTotal(stock.price, holding.lots)),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Grafik sederhana: porsi saham ini dalam portofolio.
                  LinearProgressIndicator(
                    value: value == 0 ? 0 : tradeTotal(stock.price, holding.lots) / value,
                    minHeight: 8,
                    backgroundColor: AppColors.soft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _row(String label, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
