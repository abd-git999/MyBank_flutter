import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class ChangePinPage extends StatefulWidget {
  const ChangePinPage({super.key});

  @override
  State<ChangePinPage> createState() => _ChangePinPageState();
}

class _ChangePinPageState extends State<ChangePinPage> {
  final currentPinController = TextEditingController();
  final newPinController = TextEditingController();
  final confirmPinController = TextEditingController();

  bool isLoading = false;
  bool hasExistingPin = false;

  @override
  void initState() {
    super.initState();
    checkExistingPin();
  }

  Future<void> checkExistingPin() async {
    final pin = await AuthService.getTransactionPin();

    if (!mounted) return;

    setState(() {
      hasExistingPin = pin != null;
    });
  }

  @override
  void dispose() {
    currentPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> savePin() async {
    final currentPin = currentPinController.text.trim();
    final newPin = newPinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (hasExistingPin && currentPin.isEmpty) {
      showMessage('Enter your current PIN.');
      return;
    }

    if (newPin.length != 4 || !RegExp(r'^\d{4}$').hasMatch(newPin)) {
      showMessage('New PIN must contain exactly 4 digits.');
      return;
    }

    if (newPin != confirmPin) {
      showMessage('PIN confirmation does not match.');
      return;
    }

    if (newPin == currentPin && hasExistingPin) {
      showMessage('New PIN must be different.');
      return;
    }

    setState(() => isLoading = true);

    final success = await AuthService.updateTransactionPin(
      currentPin: currentPin,
      newPin: newPin,
    );

    if (!mounted) return;

    setState(() => isLoading = false);

    if (success) {
      showMessage('Transaction PIN saved successfully!');
      Navigator.pop(context);
    } else {
      showMessage('Your current PIN is incorrect.');
    }
  }

  Widget pinField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: const Icon(Icons.pin_outlined),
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
        title: const Text('Change Transaction PIN'),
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
              'Secure Your Transactions',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Create a 4-digit PIN to protect your banking operations.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 30),

            if (hasExistingPin) ...[
              pinField(label: 'Current PIN', controller: currentPinController),
              const SizedBox(height: 18),
            ],

            pinField(label: 'New 4-Digit PIN', controller: newPinController),
            const SizedBox(height: 18),

            pinField(
              label: 'Confirm New PIN',
              controller: confirmPinController,
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isLoading ? null : savePin,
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
                      'SAVE TRANSACTION PIN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
