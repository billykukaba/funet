import 'package:flutter/material.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/features/auth/presentation/auth_gate.dart';

class FunetApp extends StatelessWidget {
  const FunetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUNET',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: FunetTheme.darkTheme,
      darkTheme: FunetTheme.darkTheme,
      home: const AuthGate(),
    );
  }
}
