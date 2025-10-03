import 'package:flutter/material.dart';
import 'dart:math';

class HomePage extends StatelessWidget {
  final Color card = Color(0xFF2F3640);
  final Color cardAlt = Color(0xFF2A323A);

  HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final surfaceContainerColor = Theme.of(
      context,
    ).colorScheme.surfaceContainer;
    final scrim = Theme.of(context).colorScheme.scrim;
    final ringFontColor = Theme.of(context).colorScheme.tertiaryFixed;
    final media = MediaQuery.of(context);
    final w = media.size.width;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header com saudação e avatar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Olá, Administrador',
                            style: TextStyle(
                              color: primary,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Vamos ver a sua saúde hoje!',
                            style: TextStyle(color: primary, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    // avatar com indicador vermelho (notificação)
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundImage: NetworkImage(
                            'https://picsum.photos/seed/pic/200',
                          ), // placeholder
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18),

              // Card principal (streaks + progress)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: surfaceContainerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue sua streak!',
                      style: TextStyle(
                        color: scrim,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    // Streak row (dias com círculos)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < streakData.length; i++)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 1),
                              child: StreakCircle(
                                dayNumber: streakData[i].dayNumber,
                                shortLabel: streakData[i].label,
                                active: streakData[i].active,
                                highlighted: streakData[i].highlighted,
                                primaryColor: Color(0xFFFF6E15),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18),
                    // calorias (anel grande)
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Calorias Ingeridas:',
                            style: TextStyle(color: scrim),
                          ),
                          SizedBox(height: 12),
                          SizedBox(
                            width: w * 0.35,
                            height: w * 0.35,
                            child: ProgressRing(
                              percentage: 0.74,
                              strokeWidth: 12,
                              ringBackground: Color(0xFF59606A),
                              ringColor: secondary,
                              insideText: '740\nkcal',
                              insideTextStyle: TextStyle(
                                color: ringFontColor,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 22),

              // Acesso Rápido (título)
              Text(
                'Acesso Rápido',
                style: TextStyle(
                  color: primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),

              // Grid de cards 2x2
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                physics: NeverScrollableScrollPhysics(),
                childAspectRatio: 1.6,
                children: [
                  QuickCard(
                    title: 'Meus Treinos',
                    subtitle: '5 rotinas salvas',
                    icon: Icons.fitness_center,
                    color: secondary,
                  ),
                  QuickCard(
                    title: 'Minhas Dietas',
                    subtitle: '5 refeições salvas',
                    icon: Icons.restaurant_menu,
                    color: secondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Widgets & helpers ----------

class QuickCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const QuickCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final bg = Theme.of(context).cardColor;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(8),
            child: Icon(icon, color: color, size: 26),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: primary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StreakCircle extends StatelessWidget {
  final String dayNumber;
  final String shortLabel;
  final bool active;
  final bool highlighted;
  final Color primaryColor;

  const StreakCircle({
    Key? key,
    required this.dayNumber,
    required this.shortLabel,
    this.active = false,
    this.highlighted = false,
    required this.primaryColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surface;
    final borderColor = highlighted ? primaryColor : Colors.white24;
    return Column(
      children: [
        // círculo com borda colorida se highlight
        Text(shortLabel, style: TextStyle(color: Colors.white70, fontSize: 12)),
        SizedBox(height: 6),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: highlighted ? 3 : 2),
          ),
          child: Center(
            child: Text(
              dayNumber,
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class ProgressRing extends StatelessWidget {
  final double percentage; // 0..1
  final double strokeWidth;
  final Color ringBackground;
  final Color ringColor;
  final String insideText;
  final TextStyle? insideTextStyle;

  const ProgressRing({
    super.key,
    required this.percentage,
    this.strokeWidth = 10,
    required this.ringBackground,
    required this.ringColor,
    required this.insideText,
    this.insideTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceColor = Theme.of(context).colorScheme.onInverseSurface;
    return CustomPaint(
      painter: _RingPainter(
        progress: percentage,
        stroke: strokeWidth,
        bgColor: surfaceColor,
        fgColor: ringColor,
        fillColor: Theme.of(context).colorScheme.inversePrimary
      ),
      child: Center(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          // inner circle spacing
          padding: EdgeInsets.all(strokeWidth + 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                insideText,
                textAlign: TextAlign.center,
                style: insideTextStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double stroke;
  final Color bgColor;
  final Color fgColor;
  final Color fillColor;
  _RingPainter({
    required this.progress,
    required this.stroke,
    required this.bgColor,
    required this.fgColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - stroke / 2;

    // círculo de fundo preenchido
    final fillPaint = Paint()
      ..color = fillColor// cor de fundo interno
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: -pi / 2 + 2 * pi * progress,
        tileMode: TileMode.clamp,
        colors: [fgColor, fgColor.withOpacity(0.95)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // background ring (full)
    canvas.drawCircle(center, radius, bgPaint);

    // foreground arc
    final start = -pi / 2;
    final sweep = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.bgColor != bgColor ||
        oldDelegate.fgColor != fgColor;
  }
}

// ---------- sample streak data ----------
class _StreakItem {
  final String dayNumber;
  final String label;
  final bool active;
  final bool highlighted;
  _StreakItem(this.dayNumber, this.label, this.active, this.highlighted);
}

// exemplo: D S T Q Q S S (abreviações)
final List<_StreakItem> streakData = [
  _StreakItem('28', 'D', false, false),
  _StreakItem('29', 'S', true, true),
  _StreakItem('30', 'T', true, true),
  _StreakItem('1', 'Q', true, true),
  _StreakItem('2', 'Q', true, true),
  _StreakItem('3', 'S', true, false),
  _StreakItem('4', 'S', false, false),
];
