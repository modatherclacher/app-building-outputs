import 'package:flutter/material.dart';

class DayBars extends StatelessWidget {
  const DayBars({super.key, required this.values});

  final List<bool> values;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 34,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(values.length, (int index) {
          final bool done = values[index];
          final bool isToday = index == values.length - 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  height: done ? 34 : 16,
                  decoration: BoxDecoration(
                    color: done ? scheme.primary : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(5),
                    border: isToday
                        ? Border.all(
                            color: done ? scheme.primary : scheme.outline,
                            width: 1.5,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
