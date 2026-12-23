import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  static const String _upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const String _lower = 'abcdefghijkmnopqrstuvwxyz';
  static const String _numbers = '23456789';
  static const String _symbols = r'!@#$%^&*()-_=+?';

  final math.Random _random = math.Random.secure();
  int _length = 16;
  bool _useUpper = true;
  bool _useLower = true;
  bool _useNumbers = true;
  bool _useSymbols = true;
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = _generatePassword();
  }

  List<String> _activePools() {
    return [
      if (_useUpper) _upper,
      if (_useLower) _lower,
      if (_useNumbers) _numbers,
      if (_useSymbols) _symbols,
    ];
  }

  String _generatePassword() {
    final pools = _activePools();
    final all = pools.join();
    final characters = <String>[];
    for (final pool in pools) {
      characters.add(pool[_random.nextInt(pool.length)]);
    }
    while (characters.length < _length) {
      characters.add(all[_random.nextInt(all.length)]);
    }
    for (var i = characters.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final swap = characters[i];
      characters[i] = characters[j];
      characters[j] = swap;
    }
    return characters.join();
  }

  double get _entropy {
    final poolSize =
        _activePools().fold<int>(0, (sum, pool) => sum + pool.length);
    return _length * math.log(poolSize) / math.ln2;
  }

  _StrengthInfo _strengthFor(double bits) {
    if (bits < 45) {
      return const _StrengthInfo('Weak', 1);
    }
    if (bits < 65) {
      return const _StrengthInfo('Fair', 2);
    }
    if (bits < 90) {
      return const _StrengthInfo('Good', 3);
    }
    return const _StrengthInfo('Strong', 4);
  }

  Color _strengthColor(ColorScheme scheme, int level) {
    switch (level) {
      case 1:
        return scheme.error;
      case 2:
        return scheme.tertiary;
      case 3:
        return scheme.secondary;
      default:
        return scheme.primary;
    }
  }

  void _generate() {
    HapticFeedback.mediumImpact();
    setState(() => _password = _generatePassword());
  }

  void _changeLength(double value) {
    final next = value.round();
    if (next == _length) {
      return;
    }
    setState(() {
      _length = next;
      _password = _generatePassword();
    });
  }

  void _setOptions({bool? upper, bool? lower, bool? numbers, bool? symbols}) {
    final nextUpper = upper ?? _useUpper;
    final nextLower = lower ?? _useLower;
    final nextNumbers = numbers ?? _useNumbers;
    final nextSymbols = symbols ?? _useSymbols;
    if (!nextUpper && !nextLower && !nextNumbers && !nextSymbols) {
      showAppSnackBar(context, 'Keep at least one character type on.');
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _useUpper = nextUpper;
      _useLower = nextLower;
      _useNumbers = nextNumbers;
      _useSymbols = nextSymbols;
      _password = _generatePassword();
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _password));
    HapticFeedback.selectionClick();
    if (!mounted) {
      return;
    }
    showAppSnackBar(context, 'Password copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entropy = _entropy;
    final strength = _strengthFor(entropy);
    final strengthColor = _strengthColor(scheme, strength.level);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generated password',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SelectableText(
                    _password,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontFamilyFallback: const ['RobotoMono', 'Courier'],
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.shield_outlined,
                        size: 18, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Strength: ${strength.label}',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${entropy.round()} bits',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Password strength: ${strength.label}',
                  child: ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: math.min(1.0, entropy / 128),
                        minHeight: 10,
                        color: strengthColor,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Generated on this device. Nothing is saved or sent anywhere.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _generate,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Generate'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Password options',
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Length',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$_length characters',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Slider(
                value: _length.toDouble(),
                min: 8,
                max: 32,
                divisions: 24,
                label: '$_length',
                onChanged: _changeLength,
                onChangeEnd: (_) => HapticFeedback.selectionClick(),
                semanticFormatterCallback: (value) =>
                    '${value.round()} characters',
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Uppercase letters'),
                value: _useUpper,
                onChanged: (value) => _setOptions(upper: value),
                secondary: Icon(Icons.text_fields_rounded,
                    color: scheme.onSurfaceVariant),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Lowercase letters'),
                value: _useLower,
                onChanged: (value) => _setOptions(lower: value),
                secondary: Icon(Icons.text_format_rounded,
                    color: scheme.onSurfaceVariant),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Numbers'),
                value: _useNumbers,
                onChanged: (value) => _setOptions(numbers: value),
                secondary:
                    Icon(Icons.pin_rounded, color: scheme.onSurfaceVariant),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Symbols'),
                value: _useSymbols,
                onChanged: (value) => _setOptions(symbols: value),
                secondary: Icon(Icons.alternate_email_rounded,
                    color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StrengthInfo {
  const _StrengthInfo(this.label, this.level);

  final String label;
  final int level;
}
