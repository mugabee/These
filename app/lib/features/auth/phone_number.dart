/// Rwandan mobile numbers: +250 followed by 9 digits starting with 7
/// (for example 078..., 079..., 072..., 073... when written locally).
library;

const rwandaPrefix = '+250';

/// Turns what the user typed into a full number like "+250780000001",
/// or returns null if it is not a valid Rwandan mobile number.
///
/// Accepts spaces and dashes, an optional leading 0 ("0780000001"),
/// and an optional country code ("250780000001" or "+250780000001").
String? normalizeRwandanPhone(String input) {
  var digits = input.replaceAll(RegExp(r'[\s\-()]'), '');
  if (digits.startsWith('+')) digits = digits.substring(1);
  if (!RegExp(r'^\d+$').hasMatch(digits)) return null;

  if (digits.startsWith('250') && digits.length == 12) {
    digits = digits.substring(3);
  } else if (digits.startsWith('0') && digits.length == 10) {
    digits = digits.substring(1);
  }

  if (digits.length != 9 || !digits.startsWith('7')) return null;
  return '$rwandaPrefix$digits';
}

/// "+250780000001" -> "+250 780 000 001", for showing on screen.
String formatRwandanPhone(String normalized) {
  final local = normalized.substring(rwandaPrefix.length);
  return '$rwandaPrefix ${local.substring(0, 3)} ${local.substring(3, 6)} ${local.substring(6)}';
}
