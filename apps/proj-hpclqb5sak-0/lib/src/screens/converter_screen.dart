import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _valueController =
      TextEditingController(text: '1');
  _UnitCategory _category = _UnitCategory.length;
  int _fromIndex = 0;
  late int _toIndex = _category.defaultTo;
  double? _result;
  String? _error;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  _Unit get _fromUnit => _category.units[_fromIndex];

  _Unit get _toUnit => _category.units[_toIndex];

  void _selectCategory(_UnitCategory category) {
    if (category == _category) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _category = category;
      _fromIndex = 0;
      _toIndex = category.defaultTo;
      _result = null;
      _error = null;
    });
  }

  void _selectFrom(int? value) {
    if (value == null || value == _fromIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _fromIndex = value;
      _result = null;
      _error = null;
    });
  }

  void _selectTo(int? value) {
    if (value == null || value == _toIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _toIndex = value;
      _result = null;
      _error = null;
    });
  }

  void _swapUnits() {
    HapticFeedback.selectionClick();
    setState(() {
      final previousFrom = _fromIndex;
      _fromIndex = _toIndex;
      _toIndex = previousFrom;
      _error = null;
      if (_result != null) {
        final input = _parsedInput();
        if (input != null) {
          final converted = _convertValue(input);
          _result = converted.isFinite ? converted : null;
        } else {
          _result = null;
        }
      }
    });
  }

  double? _parsedInput() {
    final raw = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null || !value.isFinite) {
      return null;
    }
    return value;
  }

  double _convertValue(double value) {
    return _convertWith(value, _category, _fromIndex, _toIndex);
  }

  double _convertWith(
      double value, _UnitCategory category, int fromIndex, int toIndex) {
    if (category == _UnitCategory.temperature) {
      final celsius = switch (fromIndex) {
        0 => value,
        1 => (value - 32) * 5 / 9,
        _ => value - 273.15,
      };
      return switch (toIndex) {
        0 => celsius,
        1 => celsius * 9 / 5 + 32,
        _ => celsius + 273.15,
      };
    }
    return value *
        category.units[fromIndex].factor /
        category.units[toIndex].factor;
  }

  void _convertPressed() {
    FocusScope.of(context).unfocus();
    final input = _parsedInput();
    if (input == null) {
      HapticFeedback.mediumImpact();
      setState(() {
        _error = 'Enter a valid number, like 12.5';
        _result = null;
      });
      return;
    }
    final converted = _convertValue(input);
    if (!converted.isFinite) {
      HapticFeedback.mediumImpact();
      setState(() {
        _error = 'That value is too large to convert.';
        _result = null;
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _error = null;
      _result = converted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fromUnit = _fromUnit;
    final toUnit = _toUnit;
    final sampleValue = _convertWith(1, _category, _fromIndex, _toIndex);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Category',
          style: theme.textTheme.labelLarge
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final option in _UnitCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(option.label),
                    avatar: Icon(
                      option.icon,
                      size: 18,
                      color: option == _category
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    selected: option == _category,
                    onSelected: (_) => _selectCategory(option),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _valueController,
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: true),
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]'))
          ],
          onChanged: (_) {
            if (_error != null || _result != null) {
              setState(() {
                _error = null;
                _result = null;
              });
            }
          },
          onSubmitted: (_) => _convertPressed(),
          decoration: InputDecoration(
            labelText: 'Value to convert',
            hintText: 'Enter a number',
            errorText: _error,
            prefixIcon: const Icon(Icons.calculate_outlined),
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          key: ValueKey('from-${_category.name}-$_fromIndex'),
          initialValue: _fromIndex,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'From unit'),
          items: [
            for (var i = 0; i < _category.units.length; i++)
              DropdownMenuItem<int>(
                value: i,
                child: Text(
                  '${_category.units[i].name} (${_category.units[i].symbol})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _selectFrom,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _swapUnits,
            icon: const Icon(Icons.swap_vert_rounded),
            label: const Text('Swap units'),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(
          key: ValueKey('to-${_category.name}-$_toIndex'),
          initialValue: _toIndex,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'To unit'),
          items: [
            for (var i = 0; i < _category.units.length; i++)
              DropdownMenuItem<int>(
                value: i,
                child: Text(
                  '${_category.units[i].name} (${_category.units[i].symbol})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _selectTo,
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _convertPressed,
            icon: const Icon(Icons.sync_alt_rounded),
            label: const Text('Convert'),
          ),
        ),
        const SizedBox(height: 18),
        if (_result == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.swap_horiz_rounded,
                            color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ready to convert',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Enter a value and tap Convert. The result will appear here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Result',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${_formatConverted(_result!)} ${toUnit.symbol}',
                      maxLines: 1,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${fromUnit.name} → ${toUnit.name}',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '1 ${fromUnit.symbol} = ${_formatConverted(sampleValue)} ${toUnit.symbol}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

enum _UnitCategory {
  length('Length', Icons.straighten_rounded, 5, [
    _Unit('Meter', 'm', 1),
    _Unit('Kilometer', 'km', 1000),
    _Unit('Centimeter', 'cm', 0.01),
    _Unit('Millimeter', 'mm', 0.001),
    _Unit('Inch', 'in', 0.0254),
    _Unit('Foot', 'ft', 0.3048),
    _Unit('Yard', 'yd', 0.9144),
    _Unit('Mile', 'mi', 1609.344),
  ]),
  weight('Weight', Icons.fitness_center_rounded, 3, [
    _Unit('Kilogram', 'kg', 1),
    _Unit('Gram', 'g', 0.001),
    _Unit('Milligram', 'mg', 0.000001),
    _Unit('Pound', 'lb', 0.45359237),
    _Unit('Ounce', 'oz', 0.028349523125),
    _Unit('Stone', 'st', 6.35029318),
  ]),
  temperature('Temperature', Icons.thermostat_rounded, 1, [
    _Unit('Celsius', '°C', 1),
    _Unit('Fahrenheit', '°F', 1),
    _Unit('Kelvin', 'K', 1),
  ]),
  data('Data', Icons.storage_rounded, 2, [
    _Unit('Byte', 'B', 1),
    _Unit('Kilobyte', 'KB', 1024),
    _Unit('Megabyte', 'MB', 1048576),
    _Unit('Gigabyte', 'GB', 1073741824),
    _Unit('Terabyte', 'TB', 1099511627776),
  ]),
  volume('Volume', Icons.local_drink_rounded, 2, [
    _Unit('Liter', 'L', 1),
    _Unit('Milliliter', 'mL', 0.001),
    _Unit('US Gallon', 'gal', 3.785411784),
    _Unit('US Quart', 'qt', 0.946352946),
    _Unit('US Cup', 'cup', 0.2365882365),
    _Unit('US Fluid Ounce', 'fl oz', 0.0295735295625),
  ]);

  const _UnitCategory(this.label, this.icon, this.defaultTo, this.units);

  final String label;
  final IconData icon;
  final int defaultTo;
  final List<_Unit> units;
}

class _Unit {
  const _Unit(this.name, this.symbol, this.factor);

  final String name;
  final String symbol;
  final double factor;
}

String _formatConverted(double value) {
  if (!value.isFinite) {
    return 'Out of range';
  }
  if (value == 0) {
    return '0';
  }
  final absolute = value.abs();
  if (absolute >= 1e12 || absolute < 1e-7) {
    final raw = value.toStringAsExponential(6);
    final split = raw.indexOf('e');
    final mantissa = _trimZeros(raw.substring(0, split));
    return '$mantissa${raw.substring(split)}';
  }
  return _trimZeros(value.toStringAsPrecision(8));
}

String _trimZeros(String raw) {
  if (!raw.contains('.')) {
    return raw;
  }
  return raw.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}
