/// Times are stored in UTC and shown in Kigali time (UTC+2 all year:
/// Rwanda has no summer time).
library;

String _two(int n) => n.toString().padLeft(2, '0');

/// "12/12/2026 18:43" in Kigali time, whatever the phone's own time zone is.
String formatKigali(DateTime time) {
  final t = time.toUtc().add(const Duration(hours: 2));
  return '${_two(t.day)}/${_two(t.month)}/${t.year} ${_two(t.hour)}:${_two(t.minute)}';
}
