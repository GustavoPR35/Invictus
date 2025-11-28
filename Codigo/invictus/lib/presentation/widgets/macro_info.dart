import 'package:flutter/material.dart';

class MacroInfo extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const MacroInfo({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text('$label ($unit)', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
