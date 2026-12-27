import 'package:flutter/material.dart';
import '../logic/money.dart';

class BalanceSummary extends StatelessWidget {
  const BalanceSummary({
    required this.income,
    required this.expenses,
    super.key,
  });
  final int income;
  final int expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('REMAINING BALANCE', style: theme.textTheme.labelLarge),
          const SizedBox(height: 12),
          _amount(context, income - expenses, 'balance', large: true),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final children = [
                _detail(context, 'Total income', income, 'income'),
                _detail(context, 'Total expenses', expenses, 'expenses'),
              ];
              if (constraints.maxWidth >= 380 &&
                  MediaQuery.textScalerOf(context).scale(1) < 1.5) {
                return Row(
                  children: [
                    Expanded(child: children[0]),
                    const SizedBox(width: 20),
                    Expanded(child: children[1]),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  children[0],
                  const SizedBox(height: 16),
                  children[1],
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Totals include all transactions, regardless of filters.'),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, String label, int value, String key) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label),
          const SizedBox(height: 4),
          _amount(context, value, key),
        ],
      );

  Widget _amount(
    BuildContext context,
    int value,
    String key, {
    bool large = false,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      Money.format(value),
      key: ValueKey('total-$key'),
      style: large
          ? Theme.of(context).textTheme.headlineLarge
          : Theme.of(context).textTheme.titleLarge,
    ),
  );
}
