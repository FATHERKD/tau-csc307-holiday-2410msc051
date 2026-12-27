import 'package:flutter/material.dart';
import '../logic/gpa_calculator.dart';
import '../models/course.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});
  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _credits = TextEditingController();
  final _courses = <Course>[];
  Grade? _grade;

  @override
  void dispose() {
    _name.dispose();
    _credits.dispose();
    super.dispose();
  }

  void _addCourse() {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _courses.add(
        Course(
          name: _name.text.trim(),
          credits: int.parse(_credits.text.trim()),
          grade: _grade!,
        ),
      );
      _form.currentState!.reset();
      _name.clear();
      _credits.clear();
      _grade = null;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Make every credit count',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your courses. Your average updates with every change.',
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GPA / CGPA', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Text(
                      '${GpaCalculator.calculate(_courses).toStringAsFixed(2)} / 5.00',
                      key: const Key('gpa-result'),
                      style: theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_courses.length} courses · ${GpaCalculator.totalCredits(_courses)} credit units',
                      key: const Key('course-summary'),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enter one semester for GPA, or all completed semesters for CGPA. All listed courses are included.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Add a course', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 20),
                        TextFormField(
                          key: const Key('course-name'),
                          controller: _name,
                          decoration: const InputDecoration(
                            labelText: 'Course name / code',
                            hintText: 'e.g. CSC 307',
                            errorMaxLines: 3,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter a course name or code.'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          key: const Key('course-credits'),
                          controller: _credits,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Credit units',
                            hintText: 'e.g. 3',
                            errorMaxLines: 3,
                          ),
                          validator: GpaCalculator.validateCredits,
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<Grade>(
                          key: const Key('course-grade'),
                          initialValue: _grade,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Grade',
                            errorMaxLines: 3,
                          ),
                          items: [
                            for (final grade in Grade.values)
                              DropdownMenuItem(
                                value: grade,
                                child: Text(
                                  '${grade.label} — ${grade.points} points',
                                ),
                              ),
                          ],
                          onChanged: (grade) => setState(() => _grade = grade),
                          validator: (grade) =>
                              grade == null ? 'Choose a grade.' : null,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          key: const Key('add-course'),
                          onPressed: _addCourse,
                          icon: const Icon(Icons.add),
                          label: const Text('Add course'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Your courses', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (_courses.isEmpty)
                const Text('No courses yet. Add your first course above.'),
              for (var i = 0; i < _courses.length; i++)
                Card(
                  child: ListTile(
                    title: Text(_courses[i].name),
                    subtitle: Text(
                      '${_courses[i].credits} credits · Grade ${_courses[i].grade.label} · ${_courses[i].credits * _courses[i].grade.points} points',
                    ),
                    trailing: IconButton(
                      key: ValueKey('remove-course-$i'),
                      tooltip: 'Remove ${_courses[i].name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => _courses.removeAt(i)),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              const Text('5-point scale: A=5 · B=4 · C=3 · D=2 · E=1 · F=0'),
              const SizedBox(height: 8),
              const Text(
                'Average = total (credit units × grade points) ÷ total credit units. Entries are kept for this session only.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
