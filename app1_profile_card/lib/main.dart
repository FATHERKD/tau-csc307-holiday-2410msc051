import 'package:flutter/material.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const ProfileCardApp());

class ProfileCardApp extends StatefulWidget {
  const ProfileCardApp({super.key});

  @override
  State<ProfileCardApp> createState() => _ProfileCardAppState();
}

class _ProfileCardAppState extends State<ProfileCardApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Student Digital ID',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
    home: ProfileScreen(
      themeControl: IconButton(
        key: const Key('theme-toggle'),
        tooltip: _isDark ? 'Switch to light mode' : 'Switch to dark mode',
        onPressed: () => setState(() => _isDark = !_isDark),
        icon: Icon(
          _isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        ),
      ),
    ),
  );
}
