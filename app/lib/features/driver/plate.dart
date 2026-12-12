/// Car number plates.
///
/// Stored in capitals without spaces ("RAB123C"), the same way the database
/// stores them, and shown with spaces ("RAB 123 C").
library;

/// "rab 123-c" -> "RAB123C".
String normalizePlate(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// True if [input] looks like a plate: 4 to 12 letters and digits.
/// (Rwandan plates have several formats, e.g. RAB 123 C, GR 123 A, so we
/// stay simple and let the admin check the registration card.)
bool isValidPlate(String input) {
  final plate = normalizePlate(input);
  return plate.length >= 4 &&
      plate.length <= 12 &&
      RegExp('[A-Z]').hasMatch(plate) &&
      RegExp('[0-9]').hasMatch(plate);
}

/// "RAB123C" -> "RAB 123 C": a space wherever letters and digits meet.
String formatPlate(String plate) => normalizePlate(plate).replaceAllMapped(
  RegExp(r'(?<=[A-Z])(?=[0-9])|(?<=[0-9])(?=[A-Z])'),
  (_) => ' ',
);
