import 'package:flutter/material.dart';

class CustomProgressBar extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final double height;
  final Color backgroundColor;
  final Color fillColor;
  final double borderRadius;

  const CustomProgressBar({
    super.key,
    required this.value,
    required this.height,
    required this.backgroundColor,
    required this.fillColor,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    // Container externo = trilho; dentro, FractionallySizedBox com a largura do preenchimento
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        color: backgroundColor,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth * (value.clamp(0.0, 1.0));
            return Stack(
              children: [
                // preenchimento
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: width,
                    decoration: BoxDecoration(
                      color: fillColor,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}