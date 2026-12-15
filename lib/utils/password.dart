import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Teks acak agar dua password yang sama menghasilkan hash berbeda.
String generateSalt() {
  final random = Random.secure();
  return base64Encode(List.generate(16, (_) => random.nextInt(256)));
}

/// Password tidak disimpan apa adanya, hanya hash SHA-256 bersama salt.
String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();
