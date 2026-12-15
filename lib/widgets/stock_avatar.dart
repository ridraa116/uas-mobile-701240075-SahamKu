import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kotak biru berisi dua huruf pertama kode saham.
class StockAvatar extends StatelessWidget {
  const StockAvatar({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        code.substring(0, 2),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
