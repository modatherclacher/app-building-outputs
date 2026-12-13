import 'package:flutter/foundation.dart';

import 'invoice.dart';

/// In-memory store of invoices. Notifies listeners on every mutation.
class InvoiceStore extends ChangeNotifier {
  InvoiceStore({bool seedInvoices = false}) {
    if (seedInvoices) {
      _invoices.addAll([
        Invoice(id: 'inv-001', client: 'Acme Corp', amount: 1250.00, date: DateTime(2026, 12, 1)),
        Invoice(
          id: 'inv-002',
          client: 'Globex Ltd',
          amount: 480.50,
          date: DateTime(2026, 12, 4),
          paid: true,
        ),
        Invoice(id: 'inv-003', client: 'Initech', amount: 96.75, date: DateTime(2026, 12, 9)),
      ]);
    }
  }

  final List<Invoice> _invoices = [];

  List<Invoice> get invoices => List.unmodifiable(_invoices);

  double get totalOutstanding => _invoices
      .where((invoice) => !invoice.paid)
      .fold(0.0, (sum, invoice) => sum + invoice.amount);

  int get paidCount => _invoices.where((invoice) => invoice.paid).length;

  void addInvoice(String client, double amount) {
    _invoices.add(
      Invoice(
        id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
        client: client,
        amount: amount,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void togglePaid(String id) {
    for (final invoice in _invoices) {
      if (invoice.id == id) {
        invoice.paid = !invoice.paid;
        break;
      }
    }
    notifyListeners();
  }

  void removeInvoice(String id) {
    _invoices.removeWhere((invoice) => invoice.id == id);
    notifyListeners();
  }
}
