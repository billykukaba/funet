import 'package:flutter/material.dart';
import 'package:funet/app/funet_startup_binder.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/navigation/funet_bottom_bar_route_observer.dart';
import 'package:funet/features/auth/presentation/auth_gate.dart';
import 'package:funet/features/splash/presentation/funet_splash_gate.dart';

class FunetApp extends StatelessWidget {
  const FunetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUNET',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: FunetTheme.lightTheme,
      darkTheme: FunetTheme.darkTheme,
      navigatorObservers: [FunetBottomBarRouteObserver.instance],
      home: const FunetStartupBinder(
        child: FunetSplashGate(child: AuthGate()),
      ),
    );
  }
}
