import 'package:app3_expense_tracker/logic/money.dart';
import 'package:app3_expense_tracker/logic/transaction_ledger.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction entry(
  String id,
  int kobo,
  TransactionType type,
  TransactionCategory category,
) => Transaction(
  id: id,
  title: id,
  amountKobo: kobo,
  type: type,
  category: category,
  date: DateTime(2026, 12, 28),
);

void main() {
  late TransactionLedger ledger;
  setUp(() {
    ledger = TransactionLedger()
      ..add(
        entry(
          'salary',
          1000000,
          TransactionType.income,
          TransactionCategory.other,
        ),
      )
      ..add(
        entry(
          'lunch',
          150050,
          TransactionType.expense,
          TransactionCategory.food,
        ),
      )
      ..add(
        entry(
          'bus',
          50000,
          TransactionType.expense,
          TransactionCategory.transport,
        ),
      );
  });
  test('totals and balance include all entries and exact kobo', () {
    expect(ledger.totalIncome, 1000000);
    expect(ledger.totalExpenses, 200050);
    expect(ledger.balance, 799950);
    expect(TransactionLedger().balance, 0);
    final negative = TransactionLedger()
      ..add(
        entry('debt', 100, TransactionType.expense, TransactionCategory.other),
      );
    expect(negative.balance, -100);
  });
  test('category and type filters combine without changing global totals', () {
    expect(ledger.filtered(type: TransactionType.expense).length, 2);
    expect(
      ledger.filtered(category: TransactionCategory.food).single.id,
      'lunch',
    );
    expect(
      ledger.filtered(
        type: TransactionType.income,
        category: TransactionCategory.food,
      ),
      isEmpty,
    );
    expect(ledger.filtered(category: TransactionCategory.data), isEmpty);
    expect(ledger.filtered().length, 3);
    expect(ledger.totalExpenses, 200050);
  });
  test('delete and undo restore totals and original order exactly once', () {
    final original = ledger.transactions
        .map((transaction) => transaction.id)
        .toList();
    final removed = ledger.remove('lunch');
    expect(ledger.totalExpenses, 50000);
    ledger.undo(removed);
    ledger.undo(removed);
    expect(ledger.transactions.map((transaction) => transaction.id), original);
    expect(ledger.totalExpenses, 200050);
    expect(() => ledger.remove('missing'), throwsArgumentError);
  });
  test('undo remains safe after other changes', () {
    final removed = ledger.remove('salary');
    ledger.remove('lunch');
    ledger.remove('bus');
    ledger.undo(removed);
    expect(ledger.transactions.single.id, 'salary');
    expect(ledger.balance, 1000000);
  });
  test('money validation rejects invalid or nonpositive amounts', () {
    for (final input in [
      null,
      '',
      ' ',
      'abc',
      '0',
      '-1',
      'NaN',
      'Infinity',
      '1e999',
      '1.234',
      '10000000000',
    ]) {
      expect(Money.validate(input), isNotNull, reason: '$input');
    }
    expect(Money.parseKobo(' 1500.5 '), 150050);
    expect(Money.parseKobo('0.01'), 1);
    expect(Money.format(123456789), '₦1,234,567.89');
    expect(Money.format(-125), '-₦1.25');
    expect(() => Money.parseKobo('bad'), throwsFormatException);
  });
}
