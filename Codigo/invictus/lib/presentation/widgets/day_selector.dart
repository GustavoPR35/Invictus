import 'package:flutter/material.dart';

class DaySelectorItem extends StatelessWidget {
  final String day;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? selectedColor;
  final bool hasError;

  const DaySelectorItem({
    Key? key,
    required this.day,
    required this.isSelected,
    required this.onTap,
    this.selectedColor,
    this.hasError = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final unselectedWidget = theme.unselectedWidgetColor;
    final textColor = Colors.black;
    final bgColor;
    if (isSelected) {
      bgColor = selectedColor ?? primaryColor;
    } else {
      bgColor = unselectedWidget;
    }
    final textWeight = isSelected ? FontWeight.bold : FontWeight.normal;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
