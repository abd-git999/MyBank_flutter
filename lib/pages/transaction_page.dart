import 'package:material_ui/material_ui.dart';

import '../services/bank_service.dart';
import '../models/transaction_model.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final Color navy = const Color(0xFF061A40);
  final Color gold = const Color(0xFFFFD700);

  String selectedFilter = 'All';

  List<TransactionModel> getFilteredTransactions(
    List<TransactionModel> transactions,
  ) {
    if (selectedFilter == 'All') {
      return transactions;
    }

    return transactions.where((transaction) {
      return transaction.type.toLowerCase() == selectedFilter.toLowerCase();
    }).toList();
  }

  Color getTransactionColor(String type) {
    switch (type.toLowerCase()) {
      case 'deposit':
        return Colors.green;
      case 'withdraw':
        return Colors.red;
      case 'transfer':
        return Colors.orange;
      default:
        return navy;
    }
  }

  IconData getTransactionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'deposit':
        return Icons.arrow_downward;
      case 'withdraw':
        return Icons.arrow_upward;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.receipt_long;
    }
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year  $hour:$minute $period';
  }

  void showTransactionDetails(TransactionModel transaction) {
    final color = getTransactionColor(transaction.type);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Transaction Details',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: color.withAlpha(25),
                child: Icon(
                  getTransactionIcon(transaction.type),
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                transaction.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${transaction.type.toLowerCase() == 'withdraw' ? '-' : '+'}ETB ${transaction.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Divider(height: 30),
              detailRow('Transaction Type', transaction.type),
              detailRow('Description', transaction.description),
              detailRow('Date', formatDate(transaction.date)),
              detailRow('Status', 'Completed', valueColor: Colors.green),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: gold,
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Close'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: valueColor ?? navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bank = BankService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: gold,
        centerTitle: true,
        title: const Text('Transaction History'),
      ),
      body: AnimatedBuilder(
        animation: bank,
        builder: (context, child) {
          final transactions = getFilteredTransactions(bank.transactions);

          return Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Transaction Activity',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${bank.transactions.length} Transactions',
                      style: TextStyle(
                        color: gold,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Review your recent banking activities.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // FILTERS
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Deposit', 'Withdraw', 'Transfer'].map((
                      filter,
                    ) {
                      final isSelected = selectedFilter == filter;

                      return Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          selectedColor: navy,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? gold : navy,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // TRANSACTION LIST
              Expanded(
                child: transactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 75,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'No Transactions Found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Your transactions will appear here.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 5, 16, 20),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          final color = getTransactionColor(transaction.type);

                          final isWithdrawal =
                              transaction.type.toLowerCase() == 'withdraw';

                          return Card(
                            color: Colors.white,
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(13),
                              onTap: () {
                                showTransactionDetails(transaction);
                              },
                              leading: CircleAvatar(
                                radius: 25,
                                backgroundColor: color.withAlpha(25),
                                child: Icon(
                                  getTransactionIcon(transaction.type),
                                  color: color,
                                ),
                              ),
                              title: Text(
                                transaction.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: navy,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),
                                  Text(transaction.description),
                                  const SizedBox(height: 5),
                                  Text(
                                    formatDate(transaction.date),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${isWithdrawal ? '-' : '+'}ETB ${transaction.amount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    transaction.type,
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
