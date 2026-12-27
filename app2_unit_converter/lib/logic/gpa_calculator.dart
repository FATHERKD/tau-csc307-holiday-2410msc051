import '../models/course.dart';

abstract final class GpaCalculator {
  static String? validateCredits(String? text) {
    final credits = int.tryParse(text?.trim() ?? '');
    if (credits == null || credits <= 0) {
      return 'Enter positive whole credit units.';
    }
    // Keep totals exact on Flutter web as well as native platforms.
    if (credits > 1000000) {
      return 'Credit units are too large (maximum 1000000).';
    }
    return null;
  }

  static int totalCredits(Iterable<Course> courses) =>
      courses.fold(0, (sum, course) => sum + course.credits);

  static double calculate(Iterable<Course> courses) {
    if (courses.any((course) => validateCredits('${course.credits}') != null)) {
      throw ArgumentError('Courses require valid positive credit units.');
    }
    final credits = totalCredits(courses);
    if (credits == 0) return 0;
    final points = courses.fold<double>(
      0,
      (sum, course) => sum + course.credits * course.grade.points,
    );
    return points / credits;
  }
}
