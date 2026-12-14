import 'package:material_ui/material_ui.dart';

import '../services/bank_service.dart';
import '../services/auth_service.dart';
import 'change_pin_page.dart';

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController accountController = TextEditingController();

  String selectedMethod = 'Bank Account';

  final Color navy = const Color(0xFF061A40);
  final Color gold = const Color(0xFFFFD700);

  @override
  void dispose() {
    amountController.dispose();
    accountController.dispose();
    super.dispose();
  }

  Future<bool> verifyTransactionPin() async {
    final savedPin = await AuthService.getTransactionPin();

    if (!mounted) return false;

    if (savedPin == null) {
      final createPin = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Transaction PIN Required'),
          content: const Text(
            'Please create a transaction PIN before withdrawing money.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Create PIN'),
            ),
          ],
        ),
      );

      if (createPin == true && mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChangePinPage()),
        );
      }

      return false;
    }

    String enteredPin = '';

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify Transaction PIN'),
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          onChanged: (value) {
            enteredPin = value.trim();
          },
          decoration: const InputDecoration(
            labelText: 'Enter your 4-digit PIN',
            prefixIcon: Icon(Icons.lock_outline),
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(enteredPin),
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return false;

    if (result != savedPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect transaction PIN!'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> makeWithdrawal() async {
    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount.')));
      return;
    }

    if (accountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your account or phone number.')),
      );
      return;
    }

    if (amount > BankService.instance.balance) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Insufficient balance!')));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Withdrawal'),
        content: Text(
          'Withdraw ETB ${amount.toStringAsFixed(2)} using $selectedMethod?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final pinVerified = await verifyTransactionPin();

    if (!pinVerified || !mounted) return;

    final success = BankService.instance.withdraw(amount);

    if (success) {
      amountController.clear();
      accountController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Withdrawal completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Withdrawal failed. Check your balance.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bank = BankService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: gold,
        title: const Text('Withdraw Money'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedBuilder(
              animation: bank,
              builder: (context, child) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Available Balance',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ETB ${bank.balance.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: gold,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 25),
            const Text(
              'Withdrawal Amount',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                prefixText: 'ETB ',
                hintText: 'Enter amount',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Withdrawal Method',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...['Bank Account', 'Mobile Money', 'ATM'].map((method) {
              return Card(
                color: Colors.white,
                child: RadioListTile<String>(
                  activeColor: navy,
                  title: Text(method),
                  value: method,
                  groupValue: selectedMethod,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedMethod = value);
                    }
                  },
                ),
              );
            }),
            const SizedBox(height: 20),
            const Text(
              'Account or Phone Number',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: accountController,
              decoration: InputDecoration(
                hintText: 'Enter account or phone number',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: makeWithdrawal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: gold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Confirm Withdrawal',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
