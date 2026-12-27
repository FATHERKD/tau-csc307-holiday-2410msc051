import 'package:app2_unit_converter/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> addCourse(
  WidgetTester tester,
  String name,
  String credits,
  String grade,
) async {
  await tester.enterText(find.byKey(const Key('course-name')), name);
  await tester.enterText(find.byKey(const Key('course-credits')), credits);
  await tapVisible(tester, find.byKey(const Key('course-grade')));
  await tester.tap(find.text(grade).last);
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(const Key('add-course')));
}

void main() {
  testWidgets('converter validates inputs and converts negative temperatures', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartCalculatorApp());
    await tapVisible(tester, find.byKey(const Key('convert')));
    expect(find.text('Enter a value.'), findsOneWidget);
    for (final value in ['abc', 'NaN', 'Infinity']) {
      await tester.enterText(find.byKey(const Key('conversion-value')), value);
      await tapVisible(tester, find.byKey(const Key('convert')));
      expect(find.text('Enter a finite number.'), findsOneWidget);
    }
    await tester.enterText(find.byKey(const Key('conversion-value')), '-40');
    await tapVisible(tester, find.byKey(const Key('convert')));
    expect(find.text('-40.0000 °F'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('category')));
    await tester.tap(find.text('Length').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('conversion-value')), '0');
    await tapVisible(tester, find.byKey(const Key('convert')));
    expect(find.text('Enter a value greater than zero.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('conversion-value')), '1');
    await tapVisible(tester, find.byKey(const Key('convert')));
    expect(find.text('3.2808 ft'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'course validation, weighted average and removal update the result',
    (tester) async {
      await tester.pumpWidget(const SmartCalculatorApp());
      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('add-course')));
      expect(find.text('Enter a course name or code.'), findsOneWidget);
      expect(find.text('Enter positive whole credit units.'), findsOneWidget);
      expect(find.text('Choose a grade.'), findsOneWidget);
      for (final value in ['abc', '0', '-3', '1.5']) {
        await tester.enterText(find.byKey(const Key('course-credits')), value);
        await tapVisible(tester, find.byKey(const Key('add-course')));
        expect(find.text('Enter positive whole credit units.'), findsOneWidget);
      }
      await addCourse(tester, 'CSC 307', '3', 'A — 5 points');
      expect(find.text('5.00 / 5.00'), findsOneWidget);
      await addCourse(tester, 'MTH 301', '2', 'C — 3 points');
      expect(find.text('4.20 / 5.00'), findsOneWidget);
      expect(find.text('2 courses · 5 credit units'), findsOneWidget);
      await tester.tap(find.text('Unit Converter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();
      expect(find.text('4.20 / 5.00'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('remove-course-0')));
      expect(find.text('3.00 / 5.00'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('remove-course-0')));
      expect(find.text('0.00 / 5.00'), findsOneWidget);
      expect(
        find.text('No courses yet. Add your first course above.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(280, 480),
    const Size(320, 568),
    const Size(1024, 768),
  ]) {
    testWidgets('both tabs work at $size without overflow', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const SmartCalculatorApp());
      await tester.enterText(find.byKey(const Key('conversion-value')), '100');
      await tapVisible(tester, find.byKey(const Key('convert')));
      expect(find.text('212.0000 °F'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();
      await addCourse(
        tester,
        'A very long course name for responsive layout',
        '3',
        'B — 4 points',
      );
      expect(find.text('4.00 / 5.00'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('remove-course-0')));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('large text remains usable in both tabs', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SmartCalculatorApp());
    await tapVisible(tester, find.byKey(const Key('convert')));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('add-course')));
    expect(tester.takeException(), isNull);
  });
}
