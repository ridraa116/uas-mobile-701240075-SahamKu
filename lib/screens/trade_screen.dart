import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/trade.dart';
import '../providers/market_provider.dart';
import '../utils/format.dart';
import '../utils/trade_logic.dart';
import '../widgets/gradient_panel.dart';
import '../widgets/state_views.dart';

class TradeScreen extends StatefulWidget {
  const TradeScreen({super.key, required this.stockId, required this.type});

  final int stockId;
  final TradeType type;

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lots = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _lots.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final market = context.read<MarketProvider>();
    final stock = market.stockById(widget.stockId);
    if (stock == null) return;

    setState(() => _processing = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await market.trade(stock, widget.type, int.parse(_lots.text));
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Transaksi berhasil')));
    } on StateError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      if (mounted) setState(() => _processing = false);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Transaksi gagal: $e')));
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final stock = market.stockById(widget.stockId);
    final isBuy = widget.type == TradeType.buy;
    final title = isBuy ? 'Beli' : 'Jual';

    if (stock == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const EmptyView(message: 'Saham sudah tidak tersedia'),
      );
    }
    final owned = market.holdingFor(widget.stockId)?.lots ?? 0;
    final lots = int.tryParse(_lots.text) ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text('$title ${stock.code}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GradientPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${stock.name}\n${rupiah(stock.price)} per lembar'),
                  const SizedBox(height: 8),
                  Text(
                    isBuy ? 'Saldo: ${rupiah(market.balance)}' : 'Dimiliki: $owned lot',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lots,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Jumlah lot'),
              onChanged: (_) => setState(() {}),
              // Selama transaksi diproses, validasi tidak dijalankan ulang.
              validator: (v) => _processing
                  ? null
                  : validateLots(
                      input: v,
                      isBuy: isBuy,
                      price: stock.price,
                      balance: market.balance,
                      ownedLots: owned,
                    ),
            ),
            const SizedBox(height: 16),
            Text('Total: ${rupiah(tradeTotal(stock.price, lots))}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _processing ? null : _submit,
              child: Text(_processing ? 'Memproses...' : '$title sekarang'),
            ),
          ],
        ),
      ),
    );
  }
}
