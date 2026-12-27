import 'package:app2_unit_converter/logic/gpa_calculator.dart';
import 'package:app2_unit_converter/models/course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('grade mapping follows A=5 through F=0', () {
    expect(Grade.values.map((grade) => grade.points), [5, 4, 3, 2, 1, 0]);
  });
  test(
    'average is credit weighted, includes failures and handles empty lists',
    () {
      final courses = [
        const Course(name: 'CSC 307', credits: 3, grade: Grade.a),
        const Course(name: 'MTH 301', credits: 2, grade: Grade.c),
        const Course(name: 'GST 301', credits: 1, grade: Grade.f),
      ];
      expect(GpaCalculator.calculate([]), 0);
      expect(GpaCalculator.totalCredits(courses), 6);
      expect(GpaCalculator.calculate(courses), closeTo(3.5, 1e-9));
      courses.removeLast();
      expect(GpaCalculator.calculate(courses), closeTo(4.2, 1e-9));
      expect(
        GpaCalculator.calculate([
          const Course(name: 'F', credits: 3, grade: Grade.f),
        ]),
        0,
      );
    },
  );
  test(
    'credits reject missing, zero, negative, fractional and invalid numbers',
    () {
      for (final value in [
        null,
        '',
        '0',
        '-1',
        'abc',
        'NaN',
        'Infinity',
        '1.5',
        '1000001',
      ]) {
        expect(GpaCalculator.validateCredits(value), isNotNull);
      }
      expect(GpaCalculator.validateCredits(' 3 '), isNull);
      expect(
        () => GpaCalculator.calculate([
          const Course(name: 'Bad', credits: 0, grade: Grade.a),
        ]),
        throwsArgumentError,
      );
    },
  );
}
