import 'package:flutter/material.dart';
import '../app_theme.dart';

class MetricCard extends StatelessWidget {
  final String  label;
  final int     value;
  final String  unit;
  final IconData icon;
  final Color   color;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final hasData = value > 0;

    return Container(
      padding:    const EdgeInsets.all(14),
      decoration: hasData ? glowDecoration(color) : cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + label row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.15),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(unit,
                  style: AppText.caption.copyWith(
                      color: color.withOpacity(0.8),
                      fontWeight: FontWeight.w700,
                      fontSize: 10)),
            ],
          ),

          const SizedBox(height: 10),

          // Value
          Text(
            hasData ? '$value' : '--',
            style: TextStyle(
              fontFamily:  'RobotoMono',
              fontSize:    28,
              fontWeight:  FontWeight.w700,
              color:       hasData ? color : AppColors.textMuted,
              letterSpacing: -0.5,
              height:      1.0,
            ),
          ),

          const SizedBox(height: 4),

          Text(label, style: AppText.label),
        ],
      ),
    );
  }
}
