import 'package:flutter/material.dart';

class DaySelectorItem extends StatelessWidget {
  final String day;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? selectedColor;

  const DaySelectorItem({
    Key? key,
    required this.day,
    required this.isSelected,
    required this.onTap,
    this.selectedColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final unselectedWidget = theme.unselectedWidgetColor;
    final textColor = theme.navigationBarTheme.backgroundColor;
    final bgColor;
    if (isSelected) {
      bgColor = selectedColor ?? primaryColor;
    } else {
      bgColor = unselectedWidget;
    }
    final textWeight = isSelected ? FontWeight.bold : FontWeight.normal;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day,
              style: TextStyle(color: textColor, fontWeight: textWeight),
            ),
          ],
        ),
      ),
    );
  }
}
