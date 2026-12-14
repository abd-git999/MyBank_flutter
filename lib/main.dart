import 'package:material_ui/material_ui.dart';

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

          themeMode: AppSettings.instance.themeMode,

          theme: ThemeData(
            primaryColor: const Color(0xFF061A40),
            scaffoldBackgroundColor: const Color(0xFFF4F6FA),
            useMaterial3: true,
            brightness: Brightness.light,
          ),

          darkTheme: ThemeData(
            primaryColor: const Color(0xFF061A40),
            scaffoldBackgroundColor: const Color(0xFF121212),
            useMaterial3: true,
            brightness: Brightness.dark,
          ),

          home: const SplashPage(),
        );
      },
    );
  }
}
