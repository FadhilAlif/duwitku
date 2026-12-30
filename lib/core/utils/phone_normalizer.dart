/// Normalisasi nomor telepon Indonesia ke format `628...` yang dipakai
/// `duwitku-bot` (BR-10).
class PhoneNormalizer {
  const PhoneNormalizer._();

  /// `0812-3456-789`, `+62 812 3456 789`, `812 3456 789` → `628123456789`.
  /// Mengembalikan string kosong bila [input] tidak mengandung angka.
  static String normalize(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';

    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (!digits.startsWith('62')) {
      digits = '62$digits';
    }
    return digits;
  }

  /// Nomor seluler Indonesia valid: `628` + 8–12 digit.
  static bool isValid(String normalized) =>
      RegExp(r'^628\d{8,12}$').hasMatch(normalized);
}
