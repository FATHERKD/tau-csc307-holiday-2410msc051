import 'package:flutter/material.dart';
import '../logic/money.dart';
import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({required this.transactionId, super.key});
  final String transactionId;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.food;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      Transaction(
        id: widget.transactionId,
        title: _title.text.trim(),
        amountKobo: Money.parseKobo(_amount.text),
        type: _type,
        category: _category,
        date: _date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add Transaction')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Give your money a story',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text('Record an income or expense in Nigerian Naira.'),
                  const SizedBox(height: 28),
                  TextFormField(
                    key: const Key('transaction-title'),
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Lunch or allowance',
                      errorMaxLines: 3,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a title.'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('transaction-amount'),
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (₦)',
                      hintText: 'e.g. 1500.50',
                      errorMaxLines: 3,
                    ),
                    validator: Money.validate,
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<TransactionType>(
                    key: const Key('transaction-type'),
                    initialValue: _type,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: TransactionType.income,
                        child: Text('Income'),
                      ),
                      DropdownMenuItem(
                        value: TransactionType.expense,
                        child: Text('Expense'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _type = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<TransactionCategory>(
                    key: const Key('transaction-category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final category in TransactionCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    key: const Key('pick-date'),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text('Date: ${formatDate(_date)}'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const Key('save-transaction'),
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: const Text('Save transaction'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Amounts support up to two decimal places. Data is kept for this session only.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
