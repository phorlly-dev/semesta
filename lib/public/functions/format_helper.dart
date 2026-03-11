import 'package:semesta/public/extensions/integer_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';

DateTime syncDate([DateTime? date, bool isLocal = true]) {
  final effectiveDate = date ?? now;
  final local = effectiveDate.toLocal();
  final utc = effectiveDate.toUtc();

  return isLocal ? local : utc;
}

String toCount(int count) => count.format;
