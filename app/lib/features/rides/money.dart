import 'package:intl/intl.dart';

final _thousands = NumberFormat('#,##0', 'en');

/// "3,100 RWF". Money is always whole Rwandan francs.
String formatRwf(int amount) => '${_thousands.format(amount)} RWF';
