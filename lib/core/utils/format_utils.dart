import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> initFormatUtils() async {
  await initializeDateFormatting('id_ID', null);
  Intl.defaultLocale = 'id_ID';
}

String formatCurrency(int amount, {bool withSymbol = true}) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: withSymbol ? 'Rp ' : '',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

String formatCurrencyShort(int amount) {
  if (amount >= 1000000000) {
    return '${(amount / 1000000000).toStringAsFixed(1)}M';
  } else if (amount >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(amount % 1000000 == 0 ? 0 : 1)}jt';
  } else if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}rb';
  }
  return amount.toString();
}

String formatDate(DateTime date, {String pattern = 'dd MMM yyyy'}) {
  return DateFormat(pattern, 'id_ID').format(date);
}

String formatDateTime(DateTime date, {String pattern = 'dd MMM yyyy HH:mm'}) {
  return DateFormat(pattern, 'id_ID').format(date);
}

String formatTime(DateTime date, {String pattern = 'HH:mm'}) {
  return DateFormat(pattern, 'id_ID').format(date);
}

String formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = date.difference(now).abs();
  
  if (diff.inDays > 0) {
    return '${diff.inDays} hari ${date.isAfter(now) ? 'lagi' : 'lalu'}';
  } else if (diff.inHours > 0) {
    return '${diff.inHours} jam ${date.isAfter(now) ? 'lagi' : 'lalu'}';
  } else if (diff.inMinutes > 0) {
    return '${diff.inMinutes} menit ${date.isAfter(now) ? 'lagi' : 'lalu'}';
  } else {
    return 'Baru saja';
  }
}

DateTime? parseDateTime(String? isoString) {
  if (isoString == null || isoString.isEmpty) return null;
  try {
    return DateTime.parse(isoString);
  } catch (_) {
    return null;
  }
}

String formatDuration(DateTime start, DateTime end) {
  final diff = end.difference(start);
  final days = diff.inDays;
  final hours = diff.inHours % 24;
  final minutes = diff.inMinutes % 60;
  
  final parts = <String>[];
  if (days > 0) parts.add('$days hari');
  if (hours > 0) parts.add('$hours jam');
  if (minutes > 0 && days == 0) parts.add('$minutes menit');
  
  return parts.join(' ');
}

int calculateRentalDays(DateTime start, DateTime end) {
  final diff = end.difference(start);
  final days = diff.inDays;
  final hours = diff.inHours % 24;
  return hours > 0 ? days + 1 : days;
}
