import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const Set<String> _operators = {'+', '-', '*', '/'};
  static final RegExp _trailingNumber = RegExp(r'(\d*\.?\d*)$');

  String _expression = '';
  String? _history;
  bool _justEvaluated = false;

  void _digit(String digit) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_justEvaluated) {
        _history = null;
        _expression = '';
        _justEvaluated = false;
      }
      if (_expression.endsWith('%')) {
        return;
      }
      final trailing = _trailingNumber.firstMatch(_expression)?.group(1) ?? '';
      if (trailing == '0') {
        _expression =
            '${_expression.substring(0, _expression.length - 1)}$digit';
      } else if (trailing.replaceAll('.', '').length >= 12) {
        return;
      } else {
        _expression = '$_expression$digit';
      }
    });
  }

  void _decimal() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_justEvaluated) {
        _history = null;
        _expression = '';
        _justEvaluated = false;
      }
      if (_expression.endsWith('%')) {
        return;
      }
      final trailing = _trailingNumber.firstMatch(_expression)?.group(1) ?? '';
      if (trailing.contains('.')) {
        return;
      }
      _expression = trailing.isEmpty ? '${_expression}0.' : '$_expression.';
    });
  }

  void _operator(String op) {
    if (_expression.isEmpty) {
      if (op == '-') {
        HapticFeedback.selectionClick();
        setState(() {
          _history = null;
          _justEvaluated = false;
          _expression = '-';
        });
      }
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _history = null;
      _justEvaluated = false;
      var next = _expression;
      if (next.endsWith('.')) {
        next = next.substring(0, next.length - 1);
      }
      if (next.isEmpty) {
        return;
      }
      final last = next[next.length - 1];
      if (_operators.contains(last)) {
        if (next == '-') {
          return;
        }
        next = '${next.substring(0, next.length - 1)}$op';
      } else if (RegExp(r'[\d%]$').hasMatch(next)) {
        next = '$next$op';
      } else {
        return;
      }
      _expression = next;
    });
  }

  void _percent() {
    if (_expression.isEmpty || !RegExp(r'[\d%]$').hasMatch(_expression)) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _history = null;
      _justEvaluated = false;
      if (!_expression.endsWith('%')) {
        _expression = '$_expression%';
      }
    });
  }

  void _clear() {
    HapticFeedback.mediumImpact();
    setState(() {
      _expression = '';
      _history = null;
      _justEvaluated = false;
    });
  }

  void _backspace() {
    if (_expression.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      if (_justEvaluated) {
        _expression = '';
        _history = null;
        _justEvaluated = false;
        return;
      }
      _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _equals() {
    if (_expression.isEmpty) {
      return;
    }
    final value = _evaluateExpression(_expression);
    if (value == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    if (!value.isFinite) {
      setState(() {});
      return;
    }
    setState(() {
      _history = '${_prettify(_expression)} =';
      _expression = _formatNumber(value);
      _justEvaluated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preview =
        _expression.isEmpty ? null : _evaluateExpression(_expression);
    String? errorLabel;
    if (preview != null && !preview.isFinite) {
      errorLabel =
          preview.isNaN ? 'Result is undefined' : 'Cannot divide by zero';
    }
    final expressionLabel =
        _history ?? (_expression.isEmpty ? '0' : _prettify(_expression));
    final resultLabel =
        errorLabel ?? (preview == null ? '' : _formatNumber(preview));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.65)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  expressionLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    resultLabel.isEmpty ? ' ' : resultLabel,
                    maxLines: 1,
                    style: (errorLabel != null
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.headlineMedium)
                        ?.copyWith(
                      color:
                          errorLabel != null ? scheme.error : scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                const minKeyHeight = 48.0;
                const minHeight = minKeyHeight * 5 + gap * 4;
                final keypad = _buildKeypad(theme, gap);
                if (constraints.maxHeight < minHeight) {
                  return SingleChildScrollView(
                    child: SizedBox(height: minHeight, child: keypad),
                  );
                }
                return keypad;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(ThemeData theme, double gap) {
    Widget row(List<Widget> children) {
      return Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              children[i],
            ],
          ],
        ),
      );
    }

    Widget key({
      required String label,
      String? semanticLabel,
      IconData? icon,
      required _CalcKeyKind kind,
      required VoidCallback onTap,
      int flex = 1,
    }) {
      return Expanded(
        flex: flex,
        child: _CalcKey(
          label: label,
          semanticLabel: semanticLabel,
          icon: icon,
          kind: kind,
          onTap: onTap,
        ),
      );
    }

    return Column(
      children: [
        row([
          key(
              label: 'AC',
              semanticLabel: 'Clear all',
              kind: _CalcKeyKind.action,
              onTap: _clear),
          key(
            label: '',
            icon: Icons.backspace_outlined,
            semanticLabel: 'Backspace',
            kind: _CalcKeyKind.action,
            onTap: _backspace,
          ),
          key(
              label: '%',
              semanticLabel: 'Percent',
              kind: _CalcKeyKind.action,
              onTap: _percent),
          key(
            label: '÷',
            semanticLabel: 'Divide',
            kind: _CalcKeyKind.operator,
            onTap: () => _operator('/'),
          ),
        ]),
        SizedBox(height: gap),
        row([
          key(label: '7', kind: _CalcKeyKind.digit, onTap: () => _digit('7')),
          key(label: '8', kind: _CalcKeyKind.digit, onTap: () => _digit('8')),
          key(label: '9', kind: _CalcKeyKind.digit, onTap: () => _digit('9')),
          key(
            label: '×',
            semanticLabel: 'Multiply',
            kind: _CalcKeyKind.operator,
            onTap: () => _operator('*'),
          ),
        ]),
        SizedBox(height: gap),
        row([
          key(label: '4', kind: _CalcKeyKind.digit, onTap: () => _digit('4')),
          key(label: '5', kind: _CalcKeyKind.digit, onTap: () => _digit('5')),
          key(label: '6', kind: _CalcKeyKind.digit, onTap: () => _digit('6')),
          key(
            label: '−',
            semanticLabel: 'Subtract',
            kind: _CalcKeyKind.operator,
            onTap: () => _operator('-'),
          ),
        ]),
        SizedBox(height: gap),
        row([
          key(label: '1', kind: _CalcKeyKind.digit, onTap: () => _digit('1')),
          key(label: '2', kind: _CalcKeyKind.digit, onTap: () => _digit('2')),
          key(label: '3', kind: _CalcKeyKind.digit, onTap: () => _digit('3')),
          key(
            label: '+',
            semanticLabel: 'Add',
            kind: _CalcKeyKind.operator,
            onTap: () => _operator('+'),
          ),
        ]),
        SizedBox(height: gap),
        row([
          key(
              label: '0',
              kind: _CalcKeyKind.digit,
              onTap: () => _digit('0'),
              flex: 2),
          key(
              label: '.',
              semanticLabel: 'Decimal point',
              kind: _CalcKeyKind.digit,
              onTap: _decimal),
          key(
              label: '=',
              semanticLabel: 'Equals',
              kind: _CalcKeyKind.equals,
              onTap: _equals),
        ]),
      ],
    );
  }
}

enum _CalcKeyKind { digit, action, operator, equals }

class _CalcKey extends StatelessWidget {
  const _CalcKey({
    required this.label,
    required this.semanticLabel,
    required this.icon,
    required this.kind,
    required this.onTap,
  });

  final String label;
  final String? semanticLabel;
  final IconData? icon;
  final _CalcKeyKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Color background;
    final Color foreground;
    switch (kind) {
      case _CalcKeyKind.digit:
        background = scheme.surfaceContainerHighest;
        foreground = scheme.onSurface;
        break;
      case _CalcKeyKind.action:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
        break;
      case _CalcKeyKind.operator:
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
        break;
      case _CalcKeyKind.equals:
        background = scheme.primary;
        foreground = scheme.onPrimary;
        break;
    }

    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
      child: icon != null
          ? Icon(icon,
              size: 24, color: foreground, semanticLabel: semanticLabel)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, semanticsLabel: semanticLabel),
            ),
    );
  }
}

double? _evaluateExpression(String source) {
  if (source.isEmpty) {
    return null;
  }
  final values = <double>[];
  final operators = <String>[];

  void applyTop() {
    if (operators.isEmpty) {
      return;
    }
    final op = operators.removeLast();
    if (op == 'u') {
      if (values.isNotEmpty) {
        values[values.length - 1] = -values.last;
      }
      return;
    }
    if (values.length < 2) {
      return;
    }
    final b = values.removeLast();
    final a = values.removeLast();
    switch (op) {
      case '+':
        values.add(a + b);
        break;
      case '-':
        values.add(a - b);
        break;
      case '*':
        values.add(a * b);
        break;
      case '/':
        values.add(a / b);
        break;
    }
  }

  int precedence(String op) {
    if (op == 'u') {
      return 3;
    }
    if (op == '*' || op == '/') {
      return 2;
    }
    return 1;
  }

  var index = 0;
  var expectOperand = true;
  while (index < source.length) {
    final char = source[index];
    if (char == ' ') {
      index++;
      continue;
    }
    if (_isDigit(char) || char == '.') {
      if (!expectOperand) {
        return null;
      }
      final start = index;
      var seenDot = false;
      while (index < source.length) {
        final current = source[index];
        if (_isDigit(current)) {
          index++;
        } else if (current == '.' && !seenDot) {
          seenDot = true;
          index++;
        } else {
          break;
        }
      }
      if (index < source.length &&
          (source[index] == 'e' || source[index] == 'E')) {
        final exponentStart = index;
        index++;
        if (index < source.length &&
            (source[index] == '+' || source[index] == '-')) {
          index++;
        }
        final digitsStart = index;
        while (index < source.length && _isDigit(source[index])) {
          index++;
        }
        if (index == digitsStart) {
          index = exponentStart;
        }
      }
      final value = double.tryParse(source.substring(start, index));
      if (value == null) {
        return null;
      }
      values.add(value);
      expectOperand = false;
      continue;
    }
    if (char == '%') {
      if (expectOperand || values.isEmpty) {
        return null;
      }
      values[values.length - 1] = values.last / 100.0;
      index++;
      continue;
    }
    if (char == '+' || char == '-' || char == '*' || char == '/') {
      if (expectOperand) {
        if (char == '-') {
          operators.add('u');
          index++;
          continue;
        }
        return null;
      }
      while (operators.isNotEmpty &&
          precedence(operators.last) >= precedence(char)) {
        applyTop();
      }
      operators.add(char);
      expectOperand = true;
      index++;
      continue;
    }
    return null;
  }
  if (expectOperand) {
    return null;
  }
  while (operators.isNotEmpty) {
    applyTop();
  }
  if (values.length != 1) {
    return null;
  }
  return values.single;
}

bool _isDigit(String char) {
  final code = char.codeUnitAt(0);
  return code >= 48 && code <= 57;
}

String _prettify(String expression) {
  final buffer = StringBuffer();
  for (var i = 0; i < expression.length; i++) {
    final char = expression[i];
    final isOperator = char == '+' || char == '-' || char == '*' || char == '/';
    if (!isOperator) {
      buffer.write(char);
      continue;
    }
    final previous = i > 0 ? expression[i - 1] : '';
    final hasNext = i + 1 < expression.length;
    final isExponentSign = (previous == 'e' || previous == 'E') &&
        hasNext &&
        _isDigit(expression[i + 1]);
    if (isExponentSign) {
      buffer.write(char);
      continue;
    }
    final isUnaryMinus = char == '-' &&
        (i == 0 ||
            previous == 'e' ||
            previous == 'E' ||
            '+-*/'.contains(previous));
    if (isUnaryMinus) {
      buffer.write('−');
      continue;
    }
    final symbol = switch (char) {
      '*' => '×',
      '/' => '÷',
      '-' => '−',
      _ => '+',
    };
    buffer.write(' $symbol ');
  }
  return buffer.toString().trim();
}

String _formatNumber(double value) {
  if (!value.isFinite) {
    return 'Error';
  }
  if (value == 0) {
    return '0';
  }
  final absolute = value.abs();
  if (absolute >= 1e12 || absolute < 1e-7) {
    final raw = value.toStringAsExponential(8);
    final split = raw.indexOf('e');
    var mantissa = raw.substring(0, split);
    if (mantissa.contains('.')) {
      mantissa = mantissa
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
    }
    return '$mantissa${raw.substring(split)}';
  }
  var raw = value.toStringAsFixed(8);
  if (raw.contains('.')) {
    raw = raw.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return raw;
}
