import 'package:flutter/material.dart';
import '../data/student_profile.dart';
import '../widgets/contact_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.themeControl});
  final Widget? themeControl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          key: const Key('profile-scroll'),
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'STUDENT / DIGITAL ID',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      ?themeControl,
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('My profile', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Your academic identity, at a glance.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: colors.primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 38,
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            child: Text(
                              StudentProfile.initials,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            StudentProfile.fullName,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Matric no. · ${StudentProfile.matricNumber}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _DetailBadge(text: StudentProfile.department),
                              _DetailBadge(text: StudentProfile.level),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('About me', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(StudentProfile.bio, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 28),
                  Text('Contact', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  const ContactTile(
                    icon: Icons.alternate_email,
                    label: 'Email',
                    value: StudentProfile.email,
                  ),
                  const ContactTile(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: StudentProfile.phone,
                  ),
                  const ContactTile(
                    icon: Icons.code,
                    label: 'GitHub · ${StudentProfile.github}',
                    value: StudentProfile.githubUrl,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'TAU-CSC 307 · Student profile card',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBadge extends StatelessWidget {
  const _DetailBadge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: colors.onSurface)),
    );
  }
}
