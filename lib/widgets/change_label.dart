import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Label persentase: hijau bila naik atau tetap, merah bila turun.
class ChangeLabel extends StatelessWidget {
  const ChangeLabel({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: value >= 0 ? AppColors.up : AppColors.down,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        percent(value),
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
