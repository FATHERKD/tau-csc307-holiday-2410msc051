abstract final class Money {
  static String? validate(String? input) {
    final text = input?.trim() ?? '';
    if (text.isEmpty) return 'Enter an amount.';
    final number = double.tryParse(text);
    if (number == null || !number.isFinite) {
      return 'Enter a valid numeric amount.';
    }
    if (number <= 0) return 'Amount must be greater than zero.';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Use at most two decimal places, e.g. 1500.50.';
    }
    final parts = text.split('.');
    final whole = int.tryParse(parts.first);
    if (whole == null || whole > 9999999999) {
      return 'Amount must be below ₦10,000,000,000.';
    }
    return null;
  }

  static int parseKobo(String input) {
    if (validate(input) != null) throw FormatException('Invalid amount', input);
    final parts = input.trim().split('.');
    final cents = parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0'));
    return int.parse(parts.first) * 100 + cents;
  }

  static String format(int kobo) {
    final absolute = kobo.abs();
    final whole = (absolute ~/ 100).toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${kobo < 0 ? '-' : ''}₦$whole.${(absolute % 100).toString().padLeft(2, '0')}';
  }
}

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
