import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GoParkinApp extends StatelessWidget {
  const GoParkinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Go-Parkin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(child: Text('Go-Parkin')),
      ),
    );
  }
}