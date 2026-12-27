import 'package:flutter/material.dart';
import '../logic/transaction_ledger.dart';
import '../models/transaction.dart';
import '../widgets/balance_summary.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ledger = TransactionLedger();
  TransactionCategory? _category;
  TransactionType? _type;
  int _nextId = 0;

  Future<void> _addTransaction() async {
    final transaction = await Navigator.of(context).push<Transaction>(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(transactionId: '${_nextId++}'),
      ),
    );
    if (transaction != null && mounted) {
      setState(() => _ledger.add(transaction));
    }
  }

  void _delete(Transaction transaction) {
    late RemovedTransaction removed;
    setState(() => removed = _ledger.remove(transaction.id));
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted ${transaction.title}'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (mounted) setState(() => _ledger.undo(removed));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _ledger.filtered(category: _category, type: _type);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Money')),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-transaction'),
        tooltip: 'Add transaction',
        onPressed: _addTransaction,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView.builder(
              key: const Key('transaction-list'),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: visible.length + 2 + (visible.isEmpty ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'A little clarity. Every day.',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Track your income, spending and what is left.',
                      ),
                      const SizedBox(height: 24),
                      BalanceSummary(
                        income: _ledger.totalIncome,
                        expenses: _ledger.totalExpenses,
                      ),
                      const SizedBox(height: 28),
                    ],
                  );
                }
                if (index == 1) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Transactions', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _filters(),
                      const SizedBox(height: 12),
                      Text(
                        '${visible.length} shown · Newest added first · Swipe left to delete',
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }
                if (visible.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      _ledger.transactions.isEmpty
                          ? 'No transactions yet. Tap + to add your first entry.'
                          : 'No transactions match these filters.',
                    ),
                  );
                }
                final transaction = visible[index - 2];
                return Dismissible(
                  key: ValueKey('transaction-${transaction.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _delete(transaction),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.all(24),
                    color: theme.colorScheme.errorContainer,
                    child: Icon(
                      Icons.delete_outline,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  child: TransactionTile(transaction: transaction),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters() => LayoutBuilder(
    builder: (context, constraints) {
      final category = InputDecorator(
        decoration: const InputDecoration(labelText: 'Category'),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<TransactionCategory>(
            key: const Key('filter-category'),
            value: _category,
            isExpanded: true,
            isDense: true,
            hint: const Text('All categories'),
            items: [
              const DropdownMenuItem(child: Text('All categories')),
              for (final category in TransactionCategory.values)
                DropdownMenuItem(value: category, child: Text(category.label)),
            ],
            onChanged: (value) => setState(() => _category = value),
          ),
        ),
      );
      final type = InputDecorator(
        decoration: const InputDecoration(labelText: 'Type'),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<TransactionType>(
            key: const Key('filter-type'),
            value: _type,
            isExpanded: true,
            isDense: true,
            hint: const Text('All types'),
            items: const [
              DropdownMenuItem(child: Text('All types')),
              DropdownMenuItem(
                value: TransactionType.income,
                child: Text('Income'),
              ),
              DropdownMenuItem(
                value: TransactionType.expense,
                child: Text('Expense'),
              ),
            ],
            onChanged: (value) => setState(() => _type = value),
          ),
        ),
      );
      if (constraints.maxWidth >= 500) {
        return Row(
          children: [
            Expanded(child: category),
            const SizedBox(width: 16),
            Expanded(child: type),
          ],
        );
      }
      return Column(children: [category, const SizedBox(height: 16), type]);
    },
  );
}
