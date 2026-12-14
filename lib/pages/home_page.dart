import 'package:flutter/material.dart';

import '../services/bank_service.dart';
import '../services/auth_service.dart';
import '../services/app_settings.dart';
import '../models/transaction_model.dart';

import 'deposit_page.dart';
import 'withdraw_page.dart';
import 'transfer_page.dart';
import 'transaction_page.dart';
import 'profile_page.dart';
import 'account_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color navy = Color(0xFF061A40);
  static const Color gold = Color(0xFFFFD700);

  bool hideBalance = false;

  late Future<String?> userNameFuture;

  @override
  void initState() {
    super.initState();
    userNameFuture = AuthService.getUserName();
  }

  void openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    final bank = BankService.instance;
    final theme = Theme.of(context);
    final isDark = AppSettings.instance.isDarkMode;

    final backgroundColor = isDark
        ? const Color(0xFF09162D)
        : const Color(0xFFF4F6FA);

    final cardColor = isDark ? const Color(0xFF102951) : Colors.white;

    final textColor = isDark ? Colors.white : const Color(0xFF172B4D);

    final secondaryTextColor = isDark
        ? Colors.white60
        : Colors.blueGrey.shade600;

    final accentColor = navy;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.account_balance, color: gold, size: 28),
            SizedBox(width: 10),
            Text(
              'MyBank',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 23,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => openPage(const SettingsPage()),
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
          IconButton(
            onPressed: () => openPage(const ProfilePage()),
            icon: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: AnimatedBuilder(
        animation: bank,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back!',
                  style: TextStyle(color: secondaryTextColor, fontSize: 16),
                ),

                const SizedBox(height: 5),

                FutureBuilder<String?>(
                  future: userNameFuture,
                  builder: (context, snapshot) {
                    final name = snapshot.data;

                    return Text(
                      name == null || name.isEmpty
                          ? 'Welcome to MyBank'
                          : 'Hello, $name!',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

                // BALANCE CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF061A40), Color(0xFF173B70)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: navy.withValues(alpha: 0.20),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Account Balance',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                hideBalance = !hideBalance;
                              });
                            },
                            icon: Icon(
                              hideBalance
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: gold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        hideBalance
                            ? 'ETB ••••••••'
                            : 'ETB ${bank.balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: gold,
                          fontSize: 29,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MyBank Account',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            'ACTIVE',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // QUICK ACTIONS
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.78,
                  children: [
                    _actionItem(
                      icon: Icons.add_circle,
                      title: 'Deposit',
                      color: Colors.green,
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () => openPage(const DepositPage()),
                    ),
                    _actionItem(
                      icon: Icons.money_off,
                      title: 'Withdraw',
                      color: Colors.orange,
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () => openPage(const WithdrawPage()),
                    ),
                    _actionItem(
                      icon: Icons.swap_horiz,
                      title: 'Transfer',
                      color: Colors.blue,
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () => openPage(const TransferPage()),
                    ),
                    _actionItem(
                      icon: Icons.receipt_long,
                      title: 'History',
                      color: Colors.purple,
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () => openPage(const TransactionPage()),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // RECENT TRANSACTIONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        openPage(const TransactionPage());
                      },
                      child: const Text(
                        'See All',
                        style: TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (bank.transactions.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 45,
                          color: secondaryTextColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No transactions yet',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...bank.transactions.take(5).map((
                    TransactionModel transaction,
                  ) {
                    final bool isDeposit = transaction.type == 'Deposit';

                    final Color transactionColor = isDeposit
                        ? Colors.green
                        : Colors.red;

                    final IconData transactionIcon = isDeposit
                        ? Icons.arrow_downward
                        : transaction.type == 'Withdraw'
                        ? Icons.arrow_upward
                        : Icons.swap_horiz;

                    return Card(
                      color: cardColor,
                      elevation: isDark ? 0 : 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: transactionColor.withValues(
                            alpha: 0.12,
                          ),
                          child: Icon(transactionIcon, color: transactionColor),
                        ),
                        title: Text(
                          transaction.title,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          transaction.description,
                          style: TextStyle(color: secondaryTextColor),
                        ),
                        trailing: Text(
                          '${isDeposit ? '+' : '-'} ETB '
                          '${transaction.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: transactionColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 25),

                // ACCOUNT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      openPage(const AccountPage());
                    },
                    icon: const Icon(Icons.account_balance, color: gold),
                    label: const Text(
                      'View My Account',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: gold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: cardColor,
        selectedItemColor: gold,
        unselectedItemColor: secondaryTextColor,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              openPage(const TransactionPage());
              break;
            case 2:
              openPage(const AccountPage());
              break;
            case 3:
              openPage(const ProfilePage());
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Account',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // QUICK ACTION WIDGET
  Widget _actionItem({
    required IconData icon,
    required String title,
    required Color color,
    required Color cardColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppSettings.instance.isDarkMode
                ? Colors.white10
                : Colors.grey.shade200,
          ),
          boxShadow: AppSettings.instance.isDarkMode
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.035),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
