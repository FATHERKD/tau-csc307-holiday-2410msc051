import 'package:app1_profile_card/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows student identity and biography placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(const ProfileCardApp());
    expect(find.text('KADIRI Darasimi'), findsOneWidget);
    expect(find.text('Matric no. · 24/10msc051'), findsOneWidget);
    expect(find.textContaining('Bio placeholder'), findsOneWidget);
  });
}
