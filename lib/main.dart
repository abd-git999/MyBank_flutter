import 'package:flutter/material.dart';

import 'pages/splash_page.dart';
import 'services/bank_service.dart';
import 'services/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await BankService.instance.initialize();
  await AppSettings.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MyBank',

          // Automatically switches between light and dark themes.
          themeMode: AppSettings.instance.themeMode,

          // Light Theme
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F6FA),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF061A40),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),

          // Dark Theme
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFFFD700),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),

          home: const SplashPage(),
        );
      },
    );
  }
}
