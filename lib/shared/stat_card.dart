import 'package:flutter/material.dart';

/// Dashboard-ல் ஒரு எண்ணைக் காட்டும் வண்ண அட்டை (பழைய StatCard-க்கு இணை).
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), // 12% ஒளி ஊடுருவும் தன்மை கொண்ட நிறம்
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          Text(value, style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          Text(title, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
