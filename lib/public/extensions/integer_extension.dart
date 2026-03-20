import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:semesta/public/utils/type_def.dart';

extension IntegerX on int {
  /// A helper method to format large integers into a more readable string with suffixes
  /// (K for thousands, M for millions, B for billions), used for displaying counts like followers or likes in a compact form.
  String get format {
    final v = this;
    final k = 1000;
    final m = k * k;
    final b = m * k;
    final t = b * k;

    if (v >= t) return _toFixed(t, 'T');
    if (v >= b) return _toFixed(b, 'B');
    if (v >= m) return _toFixed(m, 'M');
    if (v >= k) return _toFixed();

    return v.toString();
  }

  String _toFixed([int value = 1000, String symbol = 'K']) {
    final formatted = (this / value).toStringAsFixed(1);
    return formatted.endsWith('.0')
        ? '${formatted.split('.')[0]}$symbol'
        : '$formatted$symbol';
  }

  String get extracted {
    return NumberFormat('#,###').format(this);
  }

  String get compacted {
    return NumberFormat.compact().format(this);
  }

  String formatOr([bool detailed = false]) => detailed ? extracted : compacted;

  List<int> get digitsOf => toString().split('').map(int.parse).toList();
  AsList charsOf([bool detailed = false]) {
    return detailed ? extracted.split('') : compacted.split('');
  }
}

extension RxBoolX on RxBool {
  bool has() => value = true;
  bool nil() => value = false;
}

extension BoolX on bool {
  bool has() => true;
  bool nil() => false;
}
