class TransactionModel {
  final String title;
  final String description;
  final double amount;
  final String type;
  final DateTime date;

  TransactionModel({
    required this.title,
    required this.description,
    required this.amount,
    required this.type,
    required this.date,
  });
}
