abstract final class Formatters {
  static String formatKm(int km) => '$km km';

  static String formatCurrency(num amount) => 'INR ${amount.toStringAsFixed(0)}';

  static String formatDateIst(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final m = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm IST';
  }
}
