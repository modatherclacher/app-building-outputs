import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TipSplitterApp());
}

class TipSplitterApp extends StatelessWidget {
  const TipSplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Colors.teal;
    return MaterialApp(
      title: 'Tip Splitter Two',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const TipSplitterScreen(),
    );
  }
}

class TipSplitterScreen extends StatefulWidget {
  const TipSplitterScreen({super.key});

  @override
  State<TipSplitterScreen> createState() => _TipSplitterScreenState();
}

class _TipSplitterScreenState extends State<TipSplitterScreen> {
  static const double _maxTipPercent = 30;
  static const int _maxPeople = 20;

  final TextEditingController _billController = TextEditingController();
  double _tipPercent = 15;
  int _people = 2;

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  double get _bill =>
      double.tryParse(_billController.text.replaceAll(',', '.')) ?? 0;
  double get _tipAmount => _bill * _tipPercent / 100;
  double get _total => _bill + _tipAmount;
  double get _perPerson => _total / _people;

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  void _adjustPeople(int delta) {
    setState(() {
      _people = (_people + delta).clamp(1, _maxPeople);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tip Splitter'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _billController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*[.,]?\d{0,2}'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Bill amount',
                          prefixIcon: Icon(Icons.receipt_long_outlined),
                          prefixText: '\$ ',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Tip: ${_tipPercent.toStringAsFixed(0)}%',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Slider(
                        value: _tipPercent,
                        min: 0,
                        max: _maxTipPercent,
                        divisions: _maxTipPercent.round(),
                        label: '${_tipPercent.toStringAsFixed(0)}%',
                        onChanged: (value) => setState(() {
                          _tipPercent = value;
                        }),
                      ),
                      Row(
                        children: [
                          const Expanded(child: Text('Split between')),
                          IconButton.outlined(
                            onPressed:
                                _people > 1 ? () => _adjustPeople(-1) : null,
                            icon: const Icon(Icons.remove),
                            tooltip: 'Fewer people',
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '$_people',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: _people < _maxPeople
                                ? () => _adjustPeople(1)
                                : null,
                            icon: const Icon(Icons.add),
                            tooltip: 'More people',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ResultRow(
                        label: 'Tip',
                        value: _money(_tipAmount),
                      ),
                      _ResultRow(
                        label: 'Total',
                        value: _money(_total),
                      ),
                      const Divider(height: 24),
                      Text(
                        'Per person',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _money(_perPerson),
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
