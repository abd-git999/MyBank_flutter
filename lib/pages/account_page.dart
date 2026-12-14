import 'package:material_ui/material_ui.dart';

import '../services/bank_service.dart';
import '../services/auth_service.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  static const Color navy = Color(0xFF061A40);
  static const Color gold = Color(0xFFFFD700);

  @override
  Widget build(BuildContext context) {
    final bank = BankService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: gold,
        centerTitle: true,
        title: const Text(
          'My Account',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: bank,
        builder: (context, child) {
          return FutureBuilder<List<String?>>(
            future: Future.wait([
              AuthService.getUserName(),
              AuthService.getUserEmail(),
            ]),
            builder: (context, snapshot) {
              final userName = snapshot.data?[0] ?? 'MyBank Customer';
              final userEmail = snapshot.data?[1] ?? 'No email registered';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BANK CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [navy, Color(0xFF123B70)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: navy.withValues(alpha: 0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'MYBANK',
                                style: TextStyle(
                                  color: gold,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              Icon(
                                Icons.account_balance,
                                color: gold,
                                size: 32,
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            'Available Balance',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ETB ${bank.balance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: gold,
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            'ACCOUNT NUMBER',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '1000 2345 6789',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'ACCOUNT HOLDER',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Account Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 15),

                    _infoTile(
                      Icons.account_balance_wallet,
                      'Account Type',
                      'Savings Account',
                    ),

                    _infoTile(
                      Icons.currency_exchange,
                      'Currency',
                      'Ethiopian Birr (ETB)',
                    ),

                    _infoTile(
                      Icons.verified_user,
                      'Account Status',
                      'Active',
                      valueColor: Colors.green,
                    ),

                    _infoTile(Icons.email_outlined, 'Email Address', userEmail),

                    _infoTile(
                      Icons.calendar_today,
                      'Account Opening',
                      'December 2026',
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.orange),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This is a demonstration banking account. '
                              'The account number and other banking details '
                              'are sample information.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: navy, size: 25),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? navy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
