import 'package:flutter/material.dart';

class RadioCardOption<T> {
  final T value;
  final String label;
  final IconData icon;

  const RadioCardOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}

class RadioCardSelector<T> extends StatelessWidget {
  final List<RadioCardOption<T>> options;
  final T? groupValue;
  final ValueChanged<T?> onChanged;
  final bool hasError;
  final int itemsPerRow;
  const RadioCardSelector({
    Key? key,
    required this.options,
    required this.groupValue,
    required this.onChanged,
    this.hasError = false,
    this.itemsPerRow = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Widget> columnChildren = [];
    for (int i = 0; i < options.length; i += itemsPerRow) {
      final List<Widget> rowChildren = [];
      for (int j = 0; j < itemsPerRow; j++) {
        final int index = i + j;

        if (index < options.length) {
          final option = options[index];
          final bool isSelected = (option.value == groupValue);
          rowChildren.add(
            Expanded(child: _buildCard(context, option, isSelected, hasError)),
          );
        } else {
          rowChildren.add(Expanded(child: Container()));
        }
        if (j < itemsPerRow - 1) {
          rowChildren.add(const SizedBox(width: 20));
        }
      }
      columnChildren.add(Row(children: rowChildren));
      if (i + itemsPerRow < options.length) {
        columnChildren.add(const SizedBox(height: 20));
      }
    }
    return Column(children: columnChildren);
  }

  Widget _buildCard(
    BuildContext context,
    RadioCardOption<T> option,
    bool isSelected,
    bool hasError,
  ) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.colorScheme.surface;
    final textColor = theme.textTheme.bodyLarge!.color;
    final Color borderColor;
    if (hasError) {
      borderColor = Colors.red.shade700;
    } else {
      borderColor = primaryColor;
    }
    return GestureDetector(
      onTap: () {
        onChanged(option.value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: hasError ? 2 : 1),
        ),
        child: RadioGroup(
          groupValue: groupValue,
          onChanged: onChanged,
          child: Column(
            children: [
              Icon(option.icon, color: textColor),
              Text(option.label, style: TextStyle(color: textColor)),
              Radio<T>(
                fillColor: WidgetStateProperty.all(textColor),
                value: option.value,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
