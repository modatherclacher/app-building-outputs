import 'package:flutter/material.dart';

void main() {
  runApp(const LoadTestB2Load11App());
}

class LoadTestB2Load11App extends StatelessWidget {
  const LoadTestB2Load11App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load11',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      home: const TipCalculatorScreen(),
    );
  }
}

class TipCalculatorScreen extends StatefulWidget {
  const TipCalculatorScreen({super.key});

  @override
  State<TipCalculatorScreen> createState() => _TipCalculatorScreenState();
}

class _TipCalculatorScreenState extends State<TipCalculatorScreen> {
  final TextEditingController _billController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  double _tipPercent = 15;
  int _people = 1;

  static const List<double> _tipOptions = [10, 15, 18, 20];

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  double? get _billAmount {
    final value = double.tryParse(_billController.text.trim());
    if (value == null || value < 0) return null;
    return value;
  }

  void _calculate() {
    final bill = _billAmount;
    if (bill == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid bill amount first.')),
      );
      return;
    }
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TipResultScreen(
          billAmount: bill,
          tipPercent: _tipPercent,
          people: _people,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tip Calculator'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '🍽️ What did the bill come to?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _billController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Bill amount',
                  prefixIcon: Icon(Icons.receipt_long),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the bill amount';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                '💡 How much would you like to tip?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in _tipOptions)
                    ChoiceChip(
                      label: Text('${option.toStringAsFixed(0)}%'),
                      selected: _tipPercent == option,
                      onSelected: (_) => setState(() => _tipPercent = option),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Custom tip',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Slider(
                value: _tipPercent,
                min: 0,
                max: 30,
                divisions: 30,
                label: '${_tipPercent.toStringAsFixed(0)}%',
                onChanged: (value) => setState(() => _tipPercent = value),
              ),
              const SizedBox(height: 24),
              Text(
                '👥 Splitting the bill?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.outlined(
                    onPressed: _people > 1
                        ? () => setState(() => _people--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$_people ${_people == 1 ? 'person' : 'people'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: () => setState(() => _people++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.calculate),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Calculate tip'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TipResultScreen extends StatelessWidget {
  const TipResultScreen({
    super.key,
    required this.billAmount,
    required this.tipPercent,
    required this.people,
  });

  final double billAmount;
  final double tipPercent;
  final int people;

  String get _friendlyMessage {
    if (tipPercent >= 25) return 'Wow, a generous tipper! 💖';
    if (tipPercent >= 15) return 'Your server says thank you! 🙌';
    if (tipPercent > 0) return 'Every bit is appreciated! 😊';
    return 'No tip today — we hope the service was okay! 🙂';
  }

  String get _resultEmoji {
    if (tipPercent >= 20) return '🌟';
    if (tipPercent >= 10) return '😄';
    return '🙂';
  }

  String get _tipAmount => _money(billAmount * tipPercent / 100);
  String get _totalAmount => _money(billAmount * (1 + tipPercent / 100));
  String get _perPerson => _money(billAmount * (1 + tipPercent / 100) / people);

  static String _money(double value) => value.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Tip'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_resultEmoji, style: const TextStyle(fontSize: 72)),
                const SizedBox(height: 12),
                Text(
                  _friendlyMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 28),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '\$$_tipAmount',
                          textAlign: TextAlign.center,
                          style: textTheme.displayMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'tip on a \$${_money(billAmount)} bill',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const Divider(height: 32),
                        _SummaryRow(
                          label: 'Total with tip',
                          value: '\$$_totalAmount',
                        ),
                        if (people > 1)
                          _SummaryRow(
                            label: 'Per person ($people people)',
                            value: '\$$_perPerson',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('New calculation'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
