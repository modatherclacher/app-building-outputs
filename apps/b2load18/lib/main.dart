import 'package:flutter/material.dart';

import 'invoice.dart';
import 'invoice_store.dart';

void main() => runApp(const InvoiceApp());

class InvoiceApp extends StatelessWidget {
  const InvoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoices',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const InvoiceListPage(),
    );
  }
}

class InvoiceListPage extends StatefulWidget {
  const InvoiceListPage({super.key});

  @override
  State<InvoiceListPage> createState() => _InvoiceListPageState();
}

class _InvoiceListPageState extends State<InvoiceListPage> {
  final InvoiceStore _store = InvoiceStore(seedInvoices: true);

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final invoices = _store.invoices;
          if (invoices.isEmpty) {
            return const Center(
              child: Text(
                'No invoices yet.\nTap + to add one.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Outstanding (${_store.paidCount}/${invoices.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '\$${_store.totalOutstanding.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: invoices.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final Invoice invoice = invoices[index];
                    return Dismissible(
                      key: ValueKey<String>(invoice.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: Icon(
                          Icons.delete,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      onDismissed: (_) => _store.removeInvoice(invoice.id),
                      child: CheckboxListTile(
                        value: invoice.paid,
                        onChanged: (_) => _store.togglePaid(invoice.id),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          invoice.client,
                          style: TextStyle(
                            decoration: invoice.paid ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(invoice.formattedDate),
                        secondary: Text(
                          invoice.formattedAmount,
                          style: Theme.of(context).textTheme.titleMedium,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        tooltip: 'Add invoice',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => _AddInvoiceDialog(onAdd: _store.addInvoice),
    );
  }
}

class _AddInvoiceDialog extends StatefulWidget {
  const _AddInvoiceDialog({required this.onAdd});

  final void Function(String client, double amount) onAdd;

  @override
  State<_AddInvoiceDialog> createState() => _AddInvoiceDialogState();
}

class _AddInvoiceDialogState extends State<_AddInvoiceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _clientController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onAdd(
        _clientController.text.trim(),
        double.parse(_amountController.text.trim()),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New invoice'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _clientController,
              decoration: const InputDecoration(labelText: 'Client'),
              autofocus: true,
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a client name' : null,
            ),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                if (parsed == null || parsed <= 0) return 'Enter a positive amount';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
