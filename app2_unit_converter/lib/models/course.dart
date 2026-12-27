enum Grade {
  a(5),
  b(4),
  c(3),
  d(2),
  e(1),
  f(0);

  const Grade(this.points);
  final int points;
  String get label => name.toUpperCase();
}

class Course {
  const Course({
    required this.name,
    required this.credits,
    required this.grade,
  });
  final String name;
  final int credits;
  final Grade grade;
}
