import '../models/transaction.dart';

class RemovedTransaction {
  const RemovedTransaction(this.transaction, this.index);
  final Transaction transaction;
  final int index;
}

class TransactionLedger {
  final _transactions = <Transaction>[];

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  int get totalIncome => _total(TransactionType.income);
  int get totalExpenses => _total(TransactionType.expense);
  int get balance => totalIncome - totalExpenses;

  int _total(TransactionType type) => _transactions
      .where((transaction) => transaction.type == type)
      .fold(0, (sum, transaction) => sum + transaction.amountKobo);

  void add(Transaction transaction) {
    if (transaction.amountKobo <= 0 ||
        _transactions.any((item) => item.id == transaction.id)) {
      throw ArgumentError('Transactions need a positive amount and unique ID.');
    }
    _transactions.insert(0, transaction);
  }

  List<Transaction> filtered({
    TransactionCategory? category,
    TransactionType? type,
  }) => _transactions
      .where(
        (transaction) =>
            (category == null || transaction.category == category) &&
            (type == null || transaction.type == type),
      )
      .toList();

  RemovedTransaction remove(String id) {
    final index = _transactions.indexWhere(
      (transaction) => transaction.id == id,
    );
    if (index == -1) throw ArgumentError('Unknown transaction ID.');
    return RemovedTransaction(_transactions.removeAt(index), index);
  }

  void undo(RemovedTransaction removed) {
    if (_transactions.any(
      (transaction) => transaction.id == removed.transaction.id,
    )) {
      return;
    }
    _transactions.insert(
      removed.index.clamp(0, _transactions.length),
      removed.transaction,
    );
  }
}
