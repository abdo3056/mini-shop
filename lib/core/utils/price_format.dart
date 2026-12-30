String formatPrice(double value) {
  final bool isWhole = value == value.roundToDouble();
  return '${value.toStringAsFixed(isWhole ? 0 : 2)} EGP';
}
