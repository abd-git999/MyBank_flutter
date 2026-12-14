import 'package:material_ui/material_ui.dart';

import '../services/bank_service.dart';
import '../services/auth_service.dart';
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
  final Color navy = const Color(0xFF061A40);
  final Color gold = const Color(0xFFFFD700);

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

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.account_balance, color: gold, size: 28),
            const SizedBox(width: 10),
            const Text(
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
                // PERSONALIZED GREETING
                const Text(
                  'Welcome back!',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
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
                      style: const TextStyle(
                        color: Color(0xFF061A40),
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
                        color: navy.withValues(alpha: 0.2),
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
                        style: TextStyle(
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
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    color: Color(0xFF061A40),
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
                  children: [
                    _actionItem(
                      icon: Icons.add_circle,
                      title: 'Deposit',
                      color: Colors.green,
                      onTap: () => openPage(const DepositPage()),
                    ),
                    _actionItem(
                      icon: Icons.money_off,
                      title: 'Withdraw',
                      color: Colors.orange,
                      onTap: () => openPage(const WithdrawPage()),
                    ),
                    _actionItem(
                      icon: Icons.swap_horiz,
                      title: 'Transfer',
                      color: Colors.blue,
                      onTap: () => openPage(const TransferPage()),
                    ),
                    _actionItem(
                      icon: Icons.receipt_long,
                      title: 'History',
                      color: Colors.purple,
                      onTap: () => openPage(const TransactionPage()),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // RECENT TRANSACTIONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        color: Color(0xFF061A40),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        openPage(const TransactionPage());
                      },
                      child: Text(
                        'See All',
                        style: TextStyle(
                          color: navy,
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.receipt_long, size: 45, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'No transactions yet',
                          style: TextStyle(
                            color: Colors.grey,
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
                      color: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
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
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(transaction.description),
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
                    icon: Icon(Icons.account_balance, color: navy),
                    label: Text(
                      'View My Account',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: navy),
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
        backgroundColor: Colors.white,
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,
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
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          Container(
            width: 53,
            height: 53,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
