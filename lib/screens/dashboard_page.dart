import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor_threshold.dart';
import '../theme/app_theme.dart';
import '../widgets/pembacaan_form_dialog.dart';
import '../widgets/pembacaan_tile.dart';
import '../widgets/status_badge.dart';
import 'pengaturan_page.dart';
import 'riwayat_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Timer? _simulationTimer;
  bool _isSimulating = false;

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  StatusSiaga _statusTerbaru(SensorState state) {
    if (state.readings.isEmpty) return StatusSiaga.aman;
    final latest = state.readings.first;
    final threshold =
        state.thresholds[latest.jenisSensor] ??
        SensorThreshold.defaults[latest.jenisSensor]!;
    if (latest.nilai >= threshold.siaga) return StatusSiaga.siaga;
    if (latest.nilai >= threshold.waspada) return StatusSiaga.waspada;
    return StatusSiaga.aman;
  }

  Future<void> _addReading(BuildContext context) async {
    final result = await showDialog<PembacaanFormResult>(
      context: context,
      builder: (_) => const PembacaanFormDialog(),
    );
    if (result == null || !context.mounted) return;
    try {
      await context.read<SensorCubit>().addReading(
        jenisSensor: result.jenisSensor,
        nilai: result.nilai,
        lokasiPos: result.lokasiPos,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembacaan tersimpan di perangkat.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat menyimpan pembacaan: $error')),
        );
      }
    }
  }

  Future<void> _togglePeriodicSimulation() async {
    if (_simulationTimer != null) {
      _simulationTimer!.cancel();
      _simulationTimer = null;
      setState(() => _isSimulating = false);
      return;
    }

    try {
      await context.read<SensorCubit>().addSimulatedReading();
      if (!mounted) return;
      setState(() => _isSimulating = true);
      _simulationTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
        try {
          await context.read<SensorCubit>().addSimulatedReading();
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Simulasi berkala gagal: $error')),
            );
          }
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Simulasi sensor berjalan setiap 30 detik.'),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Simulasi gagal: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        final latestByType = <JenisSensor, PembacaanSensor>{};
        for (final reading in state.readings.reversed) {
          latestByType[reading.jenisSensor] = reading;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Siaga Bencana',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: StatusBadge(status: _statusTerbaru(state)),
              ),
              IconButton(
                tooltip: 'Pengaturan ambang',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const PengaturanPage(),
                  ),
                ),
                icon: const Icon(Icons.tune_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: context.read<SensorCubit>().load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(21),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.forest, Color(0xFF24836B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PUSAT PEMANTAUAN',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              state.readings.isEmpty
                                  ? 'Belum ada pembacaan sensor'
                                  : 'Pantau kondisi wilayah secara berkala',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.readings.isEmpty
                                  ? 'Tambahkan data manual atau buat data simulasi.'
                                  : '${state.readings.length} pembacaan tersimpan di perangkat',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppTheme.forest,
                                    ),
                                    onPressed: () => _addReading(context),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Input data'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                IconButton.filled(
                                  tooltip: _isSimulating
                                      ? 'Hentikan simulasi berkala'
                                      : 'Mulai simulasi berkala',
                                  onPressed: _togglePeriodicSimulation,
                                  style: IconButton.styleFrom(
                                    backgroundColor: _isSimulating
                                        ? Colors.white
                                        : Colors.white24,
                                    foregroundColor: _isSimulating
                                        ? AppTheme.forest
                                        : Colors.white,
                                    minimumSize: const Size(50, 50),
                                  ),
                                  icon: Icon(
                                    _isSimulating
                                        ? Icons.stop_rounded
                                        : Icons.autorenew_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SectionHeading(
                        title: 'Kondisi sensor',
                        trailingText:
                            '${JenisSensor.values.length} titik pantau',
                      ),
                      const SizedBox(height: 12),
                      ...JenisSensor.values.map((jenis) {
                        final reading = latestByType[jenis];
                        final threshold =
                            state.thresholds[jenis] ??
                            SensorThreshold.defaults[jenis]!;
                        final status = reading == null
                            ? StatusSiaga.aman
                            : reading.nilai >= threshold.siaga
                            ? StatusSiaga.siaga
                            : reading.nilai >= threshold.waspada
                            ? StatusSiaga.waspada
                            : StatusSiaga.aman;
                        return _SensorOverviewCard(
                          jenis: jenis,
                          reading: reading,
                          threshold: threshold,
                          status: status,
                        );
                      }),
                      const SizedBox(height: 22),
                      _SectionHeading(
                        title: 'Pembacaan terbaru',
                        action: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const RiwayatPage(),
                            ),
                          ),
                          child: const Text('Lihat semua'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (state.readings.isEmpty)
                        const _EmptyReadings()
                      else
                        ...state.readings
                            .take(3)
                            .map(
                              (reading) => PembacaanTile(
                                key: ValueKey(reading.id),
                                pembacaan: reading,
                              ),
                            ),
                      const SizedBox(height: 16),
                      Text(
                        'Data disimpan secara lokal. Koneksi internet tidak diperlukan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const RiwayatPage()),
            ),
            icon: const Icon(Icons.history),
            label: const Text('Riwayat'),
          ),
        );
      },
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailingText, this.action});

  final String title;
  final String? trailingText;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        if (trailingText != null)
          Text(
            trailingText!,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ?action,
      ],
    );
  }
}

class _SensorOverviewCard extends StatelessWidget {
  const _SensorOverviewCard({
    required this.jenis,
    required this.reading,
    required this.threshold,
    required this.status,
  });

  final JenisSensor jenis;
  final PembacaanSensor? reading;
  final SensorThreshold threshold;
  final StatusSiaga status;

  @override
  Widget build(BuildContext context) {
    final latest = reading == null
        ? '—'
        : '${reading!.nilai.toStringAsFixed(reading!.nilai.roundToDouble() == reading!.nilai ? 0 : 1)} ${jenis.unit}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(jenis.icon, color: AppTheme.forest, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jenis.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reading == null
                          ? 'Belum ada data'
                          : '${reading!.lokasiPos} · ${formatWaktu(reading!.waktu)}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    latest,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge(status: status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyReadings extends StatelessWidget {
  const _EmptyReadings();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.sensors_off, size: 38, color: Colors.grey.shade500),
            const SizedBox(height: 8),
            const Text(
              'Belum ada riwayat sensor',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Data yang ditambahkan akan tersimpan di perangkat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
