import 'package:intl/intl.dart';

final NumberFormat _moneyFormat = NumberFormat.currency(
  locale: 'fr_FR',
  symbol: '',
  decimalDigits: 0,
);

final DateFormat _shortDateFormat = DateFormat('dd MMM yyyy', 'fr_FR');
final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');

String formatCurrency(num value) => '${_moneyFormat.format(value).trim()} FCFA';

String formatShortDate(DateTime? date) {
  if (date == null) {
    return '--';
  }

  return _shortDateFormat.format(date);
}

String formatIsoDate(DateTime date) => _isoDateFormat.format(date);
