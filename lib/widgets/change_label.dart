import 'package:flutter/material.dart';

import '../utils/format.dart';

/// Teks persentase berwarna hijau (naik) atau merah (turun).
class ChangeLabel extends StatelessWidget {
  const ChangeLabel({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final color = value >= 0 ? Colors.green.shade700 : Colors.red.shade700;
    return Text(
      percent(value),
      style: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }
}
