import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor_threshold.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final Map<JenisSensor, TextEditingController> _waspadaControllers = {};
  final Map<JenisSensor, TextEditingController> _siagaControllers = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    final thresholds = context.read<SensorCubit>().state.thresholds;
    for (final jenis in JenisSensor.values) {
      final threshold = thresholds[jenis] ?? SensorThreshold.defaults[jenis]!;
      _waspadaControllers[jenis] = TextEditingController(
        text: _formatValue(threshold.waspada),
      );
      _siagaControllers[jenis] = TextEditingController(
        text: _formatValue(threshold.siaga),
      );
    }
  }

  String _formatValue(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  @override
  void dispose() {
    for (final controller in _waspadaControllers.values) {
      controller.dispose();
    }
    for (final controller in _siagaControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final values = <JenisSensor, SensorThreshold>{};
    for (final jenis in JenisSensor.values) {
      final waspada = double.tryParse(
        _waspadaControllers[jenis]!.text.replaceAll(',', '.'),
      );
      final siaga = double.tryParse(
        _siagaControllers[jenis]!.text.replaceAll(',', '.'),
      );
      if (waspada == null ||
          siaga == null ||
          !waspada.isFinite ||
          !siaga.isFinite ||
          waspada < 0 ||
          siaga <= waspada) {
        setState(
          () => _error = 'Isi semua ambang dengan angka valid. Nilai Siaga harus lebih besar dari Waspada.',
        );
        return;
      }
      values[jenis] = SensorThreshold(waspada: waspada, siaga: siaga);
    }

    setState(() => _error = null);
    try {
      await context.read<SensorCubit>().saveThresholds(values);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ambang batas berhasil disimpan.')),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Gagal menyimpan pengaturan: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Ambang')),
      body: BlocBuilder<SensorCubit, SensorState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [
            Text(
              'Atur batas status untuk tiap sensor. Status berubah saat nilai pembacaan mencapai atau melewati batas.',
              style: TextStyle(color: Colors.grey.shade700, height: 1.4),
            ),
            const SizedBox(height: 18),
            for (final jenis in JenisSensor.values) ...[
              _ThresholdCard(
                jenis: jenis,
                waspadaController: _waspadaControllers[jenis]!,
                siagaController: _siagaControllers[jenis]!,
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan pengaturan'),
            ),
            const SizedBox(height: 12),
            Text(
              'Pengaturan disimpan secara lokal menggunakan SharedPreferences.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThresholdCard extends StatelessWidget {
  const _ThresholdCard({
    required this.jenis,
    required this.waspadaController,
    required this.siagaController,
  });

  final JenisSensor jenis;
  final TextEditingController waspadaController;
  final TextEditingController siagaController;

  @override
  Widget build(BuildContext context) {
    final keyboard = const TextInputType.numberWithOptions(decimal: true);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(jenis.icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  jenis.label,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: waspadaController,
                    keyboardType: keyboard,
                    decoration: InputDecoration(
                      labelText: 'Waspada (${jenis.unit})',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: siagaController,
                    keyboardType: keyboard,
                    decoration: InputDecoration(
                      labelText: 'Siaga (${jenis.unit})',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
