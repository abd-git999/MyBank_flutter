import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'login_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    checkLoginSession();
  }

  Future<void> checkLoginSession() async {
    await Future.delayed(const Duration(seconds: 2));

    final loggedIn = await AuthService.isLoggedIn();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => loggedIn ? const HomePage() : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061A40),
      body: Stack(
        children: [
          // TOP GOLDEN RIBBON
          Positioned(
            top: -35,
            left: -100,
            child: Transform.rotate(
              angle: -0.3,
              child: Container(
                width: 450,
                height: 65,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8B5A00),
                      Colors.amber,
                      Color(0xFFFFE7A0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),

          // BOTTOM GOLDEN RIBBON
          Positioned(
            bottom: -55,
            right: -100,
            child: Transform.rotate(
              angle: -0.2,
              child: Container(
                width: 450,
                height: 65,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8B5A00),
                      Colors.amber,
                      Color(0xFFFFE7A0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),

          // MAIN CONTENT
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // BANK ICON
                  Container(
                    height: 220,
                    width: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.amber, width: 5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.5),
                          blurRadius: 25,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.account_balance,
                        size: 125,
                        color: Colors.amber,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    'MyBank',
                    style: TextStyle(
                      fontSize: 55,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Your Money, Your Future',
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 50),

                  const CircularProgressIndicator(color: Colors.amber),

                  const SizedBox(height: 15),

                  const Text(
                    'Loading your account...',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
