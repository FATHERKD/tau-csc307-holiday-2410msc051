import 'package:app1_profile_card/main.dart';
import 'package:app1_profile_card/data/student_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows student identity, photo and supplied contact details', (
    tester,
  ) async {
    await tester.pumpWidget(const ProfileCardApp());
    expect(find.text('KADIRI Darasimi'), findsOneWidget);
    expect(find.text('Matric no. · 24/10msc051'), findsOneWidget);
    expect(find.text(StudentProfile.bio), findsOneWidget);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      const AssetImage('assets/profile.png'),
    );
    await tester.ensureVisible(find.text('GitHub · FATEHRKD'));
    expect(find.text('darasimikadiri@gmail.com'), findsOneWidget);
    expect(find.text('+234 913 414 8997'), findsOneWidget);
    expect(find.text('https://github.com/FATEHRKD'), findsOneWidget);
  });

  testWidgets('theme toggle switches light to dark and back', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;
    expect(brightness(), Brightness.light);
    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
  });

  for (final size in [
    const Size(320, 568),
    const Size(280, 480),
    const Size(1024, 768),
  ]) {
    testWidgets('scrolls without overflow at $size in both themes', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ProfileCardApp());
      for (var mode = 0; mode < 2; mode++) {
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('https://github.com/FATEHRKD'));
        expect(
          find.text('https://github.com/FATEHRKD').hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(const Key('theme-toggle')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('theme-toggle')));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('large text fits on a small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ProfileCardApp());
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('https://github.com/FATEHRKD'));
    expect(tester.takeException(), isNull);
  });
}
