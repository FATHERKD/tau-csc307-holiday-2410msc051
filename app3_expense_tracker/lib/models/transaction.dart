enum TransactionType { income, expense }

enum TransactionCategory {
  food('Food'),
  transport('Transport'),
  data('Data'),
  other('Other');

  const TransactionCategory(this.label);
  final String label;
}

/// Amounts are stored as whole kobo to avoid floating-point rounding errors.
class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amountKobo,
    required this.type,
    required this.category,
    required this.date,
  }) : assert(amountKobo > 0);

  final String id;
  final String title;
  final int amountKobo;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
}
