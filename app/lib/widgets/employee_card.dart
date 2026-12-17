import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../utils.dart';

enum EmployeeAction { edit, delete }

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onTap,
    required this.onAction,
  });

  final Employee employee;
  final VoidCallback onTap;
  final ValueChanged<EmployeeAction> onAction;

  @override
  Widget build(BuildContext context) {
    final e = employee;
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final greenBg = dark ? const Color(0xFF173A22) : Colors.green.shade100;
    final greenFg = dark ? Colors.green.shade200 : Colors.green.shade900;

    return Card(
      key: Key('employee-${e.id}'),
      elevation: e.highlight ? 2 : 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: e.highlight ? greenBg : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: e.highlight ? Colors.green.shade600 : scheme.outlineVariant,
          width: e.highlight ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor:
                    e.highlight ? Colors.green.shade600 : scheme.primaryContainer,
                foregroundColor:
                    e.highlight ? Colors.white : scheme.onPrimaryContainer,
                child: Text(initials(e.name),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${e.designation} · ${e.department}',
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                    Text(e.email,
                        style: TextStyle(
                            fontSize: 12, color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Pill(
                          icon: Icons.event_outlined,
                          text:
                              '${prettyDate(e.joiningDate)} · ${e.tenure}',
                          fg: e.highlight ? greenFg : scheme.onSurfaceVariant,
                          bg: Colors.transparent,
                          outlined: true,
                        ),
                        _Pill(
                          icon: e.isActive
                              ? Icons.check_circle_outline
                              : Icons.pause_circle_outline,
                          text: e.isActive ? 'Active' : 'Inactive',
                          fg: e.isActive
                              ? Colors.green.shade800
                              : scheme.onSurfaceVariant,
                          bg: e.isActive
                              ? Colors.green.shade50
                              : scheme.surfaceContainerHighest,
                        ),
                        if (e.highlight)
                          _Pill(
                            icon: Icons.workspace_premium,
                            text: '5+ years',
                            fg: Colors.white,
                            bg: Colors.green.shade700,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<EmployeeAction>(
                tooltip: 'Actions',
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: EmployeeAction.edit,
                      child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit'),
                          contentPadding: EdgeInsets.zero)),
                  PopupMenuItem(
                      value: EmployeeAction.delete,
                      child: ListTile(
                          leading: Icon(Icons.delete_outline, color: Colors.red),
                          title: Text('Delete'),
                          contentPadding: EdgeInsets.zero)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.text,
    required this.fg,
    required this.bg,
    this.outlined = false,
  });
  final IconData icon;
  final String text;
  final Color fg;
  final Color bg;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: outlined ? Border.all(color: fg.withValues(alpha: 0.35)) : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 12, color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
