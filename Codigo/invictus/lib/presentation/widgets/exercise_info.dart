import 'package:flutter/material.dart';

class ExerciseInfo extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const ExerciseInfo({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    String formattedLabel = unit == 'kg' ? '$label (kg)' : '$label';
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(formattedLabel, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
