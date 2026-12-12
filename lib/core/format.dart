import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

int nowMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

String newId() => _uuid.v4();

int startOfDayMs([DateTime? at]) {
  final d = (at ?? DateTime.now()).toLocal();
  return DateTime(d.year, d.month, d.day).toUtc().millisecondsSinceEpoch;
}

int startOfNextDayMs([DateTime? at]) {
  final d = (at ?? DateTime.now()).toLocal();
  return DateTime(d.year, d.month, d.day + 1).toUtc().millisecondsSinceEpoch;
}

int startOfWeekMs([DateTime? at]) {
  final d = (at ?? DateTime.now()).toLocal();
  final monday = d.subtract(Duration(days: d.weekday - 1));
  return DateTime(monday.year, monday.month, monday.day)
      .toUtc()
      .millisecondsSinceEpoch;
}

int startOfMonthMs([DateTime? at]) {
  final d = (at ?? DateTime.now()).toLocal();
  return DateTime(d.year, d.month).toUtc().millisecondsSinceEpoch;
}

String formatMoney(int paise, {bool alwaysPaise = false}) {
  final decimals = alwaysPaise || paise % 100 != 0 ? 2 : 0;
  return NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: decimals,
  ).format(paise / 100);
}

/// Money typed by a person: "1,250", "₹1250.50". Returns paise.
int? parseMoneyToPaise(String raw) {
  final s = raw.replaceAll(RegExp(r'[^0-9.]'), '');
  if (s.isEmpty) return null;
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v.isInfinite || v < 0) return null;
  return (v * 100).round();
}

String moneyForInput(int paise) {
  final s = (paise / 100).toStringAsFixed(2);
  return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
}

/// Quantity typed by a person. Stored as thousandths (2.5 m = 2500).
int? parseQtyToMilli(String raw) {
  final s = raw.replaceAll(RegExp(r'[^0-9.]'), '');
  if (s.isEmpty) return null;
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return (v * 1000).round();
}

String formatQtyNum(int milli) {
  final v = milli / 1000;
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  if ((v * 10) == (v * 10).roundToDouble()) return v.toStringAsFixed(1);
  return v.toStringAsFixed(2);
}

String formatQty(int milli, String unit) => '${formatQtyNum(milli)} $unit';

String qtyForInput(int milli) => formatQtyNum(milli);

String formatDate(int ms) =>
    DateFormat('d MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(ms));

String formatDateShort(int ms) =>
    DateFormat('d MMM').format(DateTime.fromMillisecondsSinceEpoch(ms));

String formatDateTime(int ms) => DateFormat(
  'd MMM yyyy, h:mm a',
).format(DateTime.fromMillisecondsSinceEpoch(ms));

String formatTime(int ms) =>
    DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(ms));

String formatPeriod(int fromMs, int toMs) =>
    '${formatDateShort(fromMs)} – ${formatDate(toMs)}';

String todayKey() => DateFormat('yyMMdd').format(DateTime.now());

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
}

extension _FirstChar on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
