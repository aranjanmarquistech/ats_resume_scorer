import 'package:flutter/material.dart';
import '../features/analyze/presentation/pages/analyze_page.dart';
import 'theme.dart';

class ResumeApp extends StatelessWidget {
  const ResumeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resume Analyzer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.monochromeDark(),
      home: const AnalyzePage(),
    );
  }
}
