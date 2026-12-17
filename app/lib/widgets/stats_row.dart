import 'package:flutter/material.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    required this.total,
    required this.active,
    required this.longServing,
  });
  final int total;
  final int active;
  final int longServing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Stat(
            label: 'Total',
            value: total,
            icon: Icons.groups_outlined,
            color: Colors.indigo),
        const SizedBox(width: 10),
        _Stat(
            label: 'Active',
            value: active,
            icon: Icons.check_circle_outline,
            color: Colors.teal),
        const SizedBox(width: 10),
        _Stat(
            label: '5+ yrs (green)',
            value: longServing,
            icon: Icons.workspace_premium,
            color: Colors.green.shade700),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
