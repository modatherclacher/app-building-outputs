/// A single invoice with a client name, amount, issue date, and paid flag.
class Invoice {
  Invoice({
    required this.id,
    required this.client,
    required this.amount,
    required this.date,
    this.paid = false,
  });

  final String id;
  final String client;
  final double amount;
  final DateTime date;
  bool paid;

  String get formattedAmount => '\$${amount.toStringAsFixed(2)}';

  String get formattedDate =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
