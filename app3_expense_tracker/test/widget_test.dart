import 'package:app3_expense_tracker/logic/money.dart';
import 'package:app3_expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder get homeScroll => find
    .descendant(
      of: find.byKey(const Key('transaction-list')),
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> show(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 150, scrollable: homeScroll);
  } else {
    await tester.ensureVisible(target);
  }
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> select(WidgetTester tester, String key, String label) async {
  await tap(tester, find.byKey(Key(key)));
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> addEntry(
  WidgetTester tester,
  String title,
  String amount, {
  String type = 'Expense',
  String category = 'Food',
}) async {
  await tap(tester, find.byKey(const Key('add-transaction')));
  await tester.enterText(find.byKey(const Key('transaction-title')), title);
  await tester.enterText(find.byKey(const Key('transaction-amount')), amount);
  await select(tester, 'transaction-type', type);
  await select(tester, 'transaction-category', category);
  await tap(tester, find.byKey(const Key('save-transaction')));
}

Future<void> top(WidgetTester tester) async {
  tester.state<ScrollableState>(homeScroll).position.jumpTo(0);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('add route validates amounts, selects a date and pops on save', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    expect(find.byKey(const Key('total-balance')), findsOneWidget);
    await tap(tester, find.byKey(const Key('add-transaction')));
    await tap(tester, find.byKey(const Key('save-transaction')));
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Enter an amount.'), findsOneWidget);
    for (final value in ['abc', 'NaN', '0', '-1', '1.234']) {
      await tester.enterText(
        find.byKey(const Key('transaction-amount')),
        value,
      );
      await tap(tester, find.byKey(const Key('save-transaction')));
      expect(find.text('Add Transaction'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tap(tester, find.byKey(const Key('pick-date')));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('15').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(
      find.text('Date: ${formatDate(DateTime(now.year, now.month, 15))}'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('transaction-title')), 'Lunch');
    await tester.enterText(
      find.byKey(const Key('transaction-amount')),
      '1500.50',
    );
    await tap(tester, find.byKey(const Key('save-transaction')));
    expect(find.text('My Money'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('transaction-0')),
        matching: find.text('-₦1,500.50'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('category and type filters combine and preserve global totals', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await addEntry(
      tester,
      'Allowance',
      '10000',
      type: 'Income',
      category: 'Other',
    );
    await addEntry(tester, 'Lunch', '1500', category: 'Food');
    await addEntry(tester, 'Bus', '500', category: 'Transport');
    await select(tester, 'filter-category', 'Food');
    await show(tester, find.text('Lunch'));
    expect(find.text('Bus'), findsNothing);
    expect(find.text('Allowance'), findsNothing);
    await select(tester, 'filter-type', 'Income');
    await show(tester, find.text('No transactions match these filters.'));
    expect(find.text('No transactions match these filters.'), findsOneWidget);
    await select(tester, 'filter-category', 'All categories');
    await show(tester, find.text('Allowance'));
    expect(find.text('Lunch'), findsNothing);
    await top(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('total-balance'))).data,
      '₦8,000.00',
    );
  });

  testWidgets(
    'swipe delete and snackbar Undo restore the transaction and totals',
    (tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());
      await addEntry(
        tester,
        'Allowance',
        '10000',
        type: 'Income',
        category: 'Other',
      );
      await addEntry(tester, 'Lunch', '1500.50');
      final lunch = find.byKey(const ValueKey('transaction-1'));
      await show(tester, lunch);
      await tester.drag(lunch, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(lunch, findsNothing);
      expect(find.text('Deleted Lunch'), findsOneWidget);
      await top(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('total-balance'))).data,
        '₦10,000.00',
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await top(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('total-balance'))).data,
        '₦8,499.50',
      );
      await show(tester, lunch);
      expect(find.text('Lunch'), findsOneWidget);
    },
  );

  for (final size in [
    const Size(280, 480),
    const Size(320, 568),
    const Size(1024, 768),
  ]) {
    testWidgets('home and add screen work without overflow at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ExpenseTrackerApp());
      await addEntry(
        tester,
        'A long transaction title that wraps across the available space',
        '9999999999.99',
      );
      await show(tester, find.byKey(const ValueKey('transaction-0')));
      expect(tester.takeException(), isNull);
      await select(tester, 'filter-type', 'Expense');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('enlarged text fits the forms and transaction list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ExpenseTrackerApp());
    await addEntry(
      tester,
      'Weekly allowance',
      '25000',
      type: 'Income',
      category: 'Other',
    );
    await show(tester, find.byKey(const ValueKey('transaction-0')));
    expect(tester.takeException(), isNull);
  });
}
