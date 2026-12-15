import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/stock.dart';
import '../providers/market_provider.dart';

/// Form tambah saham (stock == null) atau ubah saham.
class StockFormScreen extends StatefulWidget {
  const StockFormScreen({super.key, this.stock});

  final Stock? stock;

  @override
  State<StockFormScreen> createState() => _StockFormScreenState();
}

class _StockFormScreenState extends State<StockFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _price;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _code = TextEditingController(text: widget.stock?.code ?? '');
    _name = TextEditingController(text: widget.stock?.name ?? '');
    _price = TextEditingController(text: widget.stock?.price.toString() ?? '');
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  String? _validateCode(String? value) {
    final code = (value ?? '').trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{4}$').hasMatch(code)) return 'Kode harus 4 huruf';
    final duplicate = context
        .read<MarketProvider>()
        .activeStocks
        .any((s) => s.code == code && s.id != widget.stock?.id);
    return duplicate ? 'Kode sudah dipakai' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final market = context.read<MarketProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final old = widget.stock;
    final price = int.parse(_price.text);
    final stock = Stock(
      id: old?.id,
      code: _code.text.trim().toUpperCase(),
      name: _name.text.trim(),
      price: price,
      // Harga lama disimpan hanya bila harga berubah.
      previousPrice: old == null
          ? price
          : (price == old.price ? old.previousPrice : old.price),
    );

    try {
      if (old == null) {
        await market.addStock(stock);
      } else {
        await market.updateStock(stock);
      }
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Data saham disimpan')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.stock == null ? 'Tambah Saham' : 'Ubah Saham')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              maxLength: 4,
              decoration: const InputDecoration(
                  labelText: 'Kode saham', prefixIcon: Icon(Icons.tag)),
              validator: _validateCode,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                  labelText: 'Nama perusahaan', prefixIcon: Icon(Icons.business)),
              validator: (v) =>
                  (v ?? '').trim().length < 3 ? 'Nama minimal 3 karakter' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                  labelText: 'Harga per lembar (Rp)', prefixIcon: Icon(Icons.payments_outlined)),
              validator: (v) {
                final price = int.tryParse(v ?? '');
                if (price == null || price < 50) return 'Harga minimal 50';
                if (price > 10000000) return 'Harga terlalu besar';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
