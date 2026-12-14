String? validateName(String? value) =>
    (value ?? '').trim().length < 3 ? 'Nama minimal 3 karakter' : null;

String? validateEmail(String? value) {
  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim());
  return valid ? null : 'Email tidak valid';
}

String? validatePassword(String? value) =>
    (value ?? '').length < 6 ? 'Password minimal 6 karakter' : null;
