import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahamku/models/stock.dart';
import 'package:sahamku/models/user.dart';
import 'package:sahamku/utils/auth_validators.dart';
import 'package:sahamku/utils/format.dart';
import 'package:sahamku/utils/password.dart';
import 'package:sahamku/utils/trade_logic.dart';
import 'package:sahamku/widgets/state_views.dart';

void main() {
  test('total transaksi dihitung per lot (100 lembar)', () {
    expect(tradeTotal(9000, 2), 1800000);
  });

  test('harga rata-rata setelah beli tambahan', () {
    final average =
        newAveragePrice(oldLots: 1, oldAverage: 1000, buyLots: 1, buyPrice: 2000);
    expect(average, 1500);
  });

  test('validasi menolak saldo kurang dan jual melebihi kepemilikan', () {
    expect(
      validateLots(input: '2', isBuy: true, price: 9000, balance: 1000000, ownedLots: 0),
      'Saldo tidak cukup',
    );
    expect(
      validateLots(input: '3', isBuy: false, price: 9000, balance: 0, ownedLots: 2),
      'Anda hanya punya 2 lot',
    );
  });

  test('model Stock bisa diubah ke Map dan kembali', () {
    const stock =
        Stock(id: 1, code: 'BBCA', name: 'Bank', price: 110, previousPrice: 100);
    final copy = Stock.fromMap(stock.toMap());
    expect(copy.code, 'BBCA');
    expect(copy.changePercent, 10);
  });

  test('validasi email dan password', () {
    expect(validateEmail('abc'), 'Email tidak valid');
    expect(validateEmail('budi@contoh.com'), null);
    expect(validatePassword('123'), 'Password minimal 6 karakter');
  });

  test('role admin dikenali', () {
    const admin = User(id: 1, name: 'Admin', email: 'a@b.com', role: 'admin');
    expect(User.fromMap(admin.toMap()).isAdmin, true);
  });

  test('hash password konsisten dan tidak menyimpan teks asli', () {
    final hash = hashPassword('rahasia1', 'salt');
    expect(hash, hashPassword('rahasia1', 'salt'));
    expect(hash, isNot(hashPassword('rahasia2', 'salt')));
    expect(hash.contains('rahasia1'), false);
  });

  test('format rupiah', () {
    expect(rupiah(1500000), 'Rp1.500.000');
    expect(rupiah(-2500), '-Rp2.500');
  });

  testWidgets('EmptyView menampilkan pesan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EmptyView(message: 'Kosong'))),
    );
    expect(find.text('Kosong'), findsOneWidget);
  });
}
