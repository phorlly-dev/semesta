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
}
