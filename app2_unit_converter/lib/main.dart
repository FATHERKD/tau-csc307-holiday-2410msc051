import 'package:flutter/material.dart';
import 'screens/converter_tab.dart';

void main() => runApp(const SmartCalculatorApp());

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Unit & CGPA Calculator',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3546A0)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Calculator'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Unit Converter'),
              Tab(text: 'CGPA'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              ConverterTab(),
              Center(child: Text('CGPA workspace coming next')),
            ],
          ),
        ),
      ),
    ),
  );
}
