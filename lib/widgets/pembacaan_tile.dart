import 'package:flutter/material.dart';

import '../models/pembacaan_sensor.dart';

String formatWaktu(DateTime waktu) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(waktu.day)}/${twoDigits(waktu.month)}/${waktu.year} '
      '${twoDigits(waktu.hour)}:${twoDigits(waktu.minute)}';
}

class PembacaanTile extends StatelessWidget {
  const PembacaanTile({super.key, required this.pembacaan, this.trailing});

  final PembacaanSensor pembacaan;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  pembacaan.jenisSensor.icon,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pembacaan.jenisSensor.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pembacaan.lokasiPos,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatWaktu(pembacaan.waktu),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    pembacaan.nilai.toStringAsFixed(
                      pembacaan.nilai == pembacaan.nilai.roundToDouble()
                          ? 0
                          : 1,
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    pembacaan.jenisSensor.unit,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              if (trailing != null) ...[const SizedBox(width: 4), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
