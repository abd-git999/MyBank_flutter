import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool isLoading = false;
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {
    if (currentController.text.isEmpty ||
        newController.text.isEmpty ||
        confirmController.text.isEmpty) {
      showMessage('Please fill in all fields.');
      return;
    }

    if (newController.text.length < 6) {
      showMessage('New password must contain at least 6 characters.');
      return;
    }

    if (newController.text != confirmController.text) {
      showMessage('New passwords do not match.');
      return;
    }

    setState(() => isLoading = true);

    final success = await AuthService.changePassword(
      currentPassword: currentController.text,
      newPassword: newController.text,
    );

    if (!mounted) return;

    setState(() => isLoading = false);

    if (success) {
      showMessage('Password changed successfully!');
      Navigator.pop(context);
    } else {
      showMessage('Your current password is incorrect.');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget passwordField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: toggle,
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF061A40);
    const gold = Color(0xFFFFD700);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        backgroundColor: navy,
        foregroundColor: gold,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.security, size: 75, color: navy),
            const SizedBox(height: 15),
            const Text(
              'Secure Your Account',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 30),

            passwordField(
              label: 'Current Password',
              controller: currentController,
              obscure: obscureCurrent,
              toggle: () => setState(() => obscureCurrent = !obscureCurrent),
            ),
            const SizedBox(height: 18),

            passwordField(
              label: 'New Password',
              controller: newController,
              obscure: obscureNew,
              toggle: () => setState(() => obscureNew = !obscureNew),
            ),
            const SizedBox(height: 18),

            passwordField(
              label: 'Confirm New Password',
              controller: confirmController,
              obscure: obscureConfirm,
              toggle: () => setState(() => obscureConfirm = !obscureConfirm),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isLoading ? null : changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: gold,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: gold)
                  : const Text(
                      'UPDATE PASSWORD',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
