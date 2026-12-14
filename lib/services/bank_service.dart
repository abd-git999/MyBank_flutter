import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction_model.dart';

class BankService extends ChangeNotifier {
  BankService._();

  static final BankService instance = BankService._();

  double balance = 25000.00;

  final List<TransactionModel> transactions = [];

  // LOAD SAVED BANK DATA
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    balance = prefs.getDouble('bank_balance') ?? 25000.00;

    final savedTransactions = prefs.getString('bank_transactions');

    if (savedTransactions != null) {
      try {
        final List<dynamic> decoded = jsonDecode(savedTransactions);

        transactions
          ..clear()
          ..addAll(
            decoded.map((item) {
              final data = Map<String, dynamic>.from(item);

              return TransactionModel(
                title: data['title'] as String,
                description: data['description'] as String,
                amount: (data['amount'] as num).toDouble(),
                type: data['type'] as String,
                date: DateTime.parse(data['date'] as String),
              );
            }),
          );
      } catch (_) {
        transactions.clear();
      }
    }

    notifyListeners();
  }

  // SAVE BANK DATA
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble('bank_balance', balance);

    final transactionData = transactions.map((transaction) {
      return {
        'title': transaction.title,
        'description': transaction.description,
        'amount': transaction.amount,
        'type': transaction.type,
        'date': transaction.date.toIso8601String(),
      };
    }).toList();

    await prefs.setString('bank_transactions', jsonEncode(transactionData));
  }

  // DEPOSIT
  void deposit(double amount) {
    if (amount <= 0) return;

    balance += amount;

    transactions.insert(
      0,
      TransactionModel(
        title: 'Deposit',
        description: 'Money deposited',
        amount: amount,
        type: 'Deposit',
        date: DateTime.now(),
      ),
    );

    notifyListeners();
    unawaited(_saveData());
  }

  // WITHDRAW
  bool withdraw(double amount) {
    if (amount <= 0 || amount > balance) {
      return false;
    }

    balance -= amount;

    transactions.insert(
      0,
      TransactionModel(
        title: 'Withdrawal',
        description: 'Money withdrawn',
        amount: amount,
        type: 'Withdraw',
        date: DateTime.now(),
      ),
    );

    notifyListeners();
    unawaited(_saveData());

    return true;
  }

  // TRANSFER
  bool transfer(double amount, String recipient) {
    if (amount <= 0 || amount > balance) {
      return false;
    }

    balance -= amount;

    transactions.insert(
      0,
      TransactionModel(
        title: 'Transfer',
        description: 'Sent to $recipient',
        amount: amount,
        type: 'Transfer',
        date: DateTime.now(),
      ),
    );

    notifyListeners();
    unawaited(_saveData());

    return true;
  }
}
