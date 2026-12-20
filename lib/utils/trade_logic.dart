
const int sharesPerLot = 100;
const int initialBalance = 100000000;

int tradeTotal(int price, int lots) => price * lots * sharesPerLot;

double newAveragePrice({
  required int oldLots,
  required double oldAverage,
  required int buyLots,
  required int buyPrice,
}) {
  final totalLots = oldLots + buyLots;
  if (totalLots == 0) return 0;
  return (oldLots * oldAverage + buyLots * buyPrice) / totalLots;
}


String? validateLots({
  required String? input,
  required bool isBuy,
  required int price,
  required int balance,
  required int ownedLots,
}) {
  final lots = int.tryParse((input ?? '').trim());
  if (lots == null) return 'Masukkan jumlah lot berupa angka bulat';
  if (lots <= 0) return 'Jumlah lot minimal 1';
  if (lots > 1000000) return 'Jumlah lot terlalu besar';
  if (isBuy && tradeTotal(price, lots) > balance) return 'Saldo tidak cukup';
  if (!isBuy && lots > ownedLots) return 'Anda hanya punya $ownedLots lot';
  return null;
}
