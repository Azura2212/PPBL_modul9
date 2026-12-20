import 'package:flutter/material.dart';

enum StatusSiaga { aman, waspada, siaga }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final StatusSiaga status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      StatusSiaga.aman => ('Aman', const Color(0xFF19704F), Icons.check_circle),
      StatusSiaga.waspada => (
        'Waspada',
        const Color(0xFFB36B00),
        Icons.warning_amber_rounded,
      ),
      StatusSiaga.siaga => (
        'Siaga',
        const Color(0xFFB42318),
        Icons.error_rounded,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
