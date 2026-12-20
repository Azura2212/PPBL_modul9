import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/pembacaan_form_dialog.dart';
import '../widgets/pembacaan_tile.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  Future<void> _edit(BuildContext context, PembacaanSensor reading) async {
    final result = await showDialog<PembacaanFormResult>(
      context: context,
      builder: (_) => PembacaanFormDialog(initial: reading),
    );
    if (result == null || !context.mounted) return;
    try {
      await context.read<SensorCubit>().updateReading(reading.id, result.nilai);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nilai pembacaan berhasil dikoreksi.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Koreksi gagal: $error')));
      }
    }
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    PembacaanSensor reading,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Hapus pembacaan?'),
            content: Text(
              'Data ${reading.jenisSensor.label} dari ${reading.lokasiPos} akan dihapus permanen.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _delete(BuildContext context, String id) async {
    try {
      await context.read<SensorCubit>().deleteReading(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembacaan telah dihapus.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Penghapusan gagal: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Sensor')),
      body: BlocBuilder<SensorCubit, SensorState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.readings.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off,
                      size: 54,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Riwayat masih kosong',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pembacaan baru akan muncul di sini dan tetap tersimpan setelah aplikasi ditutup.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${state.readings.length} data tersimpan · terbaru lebih dulu',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                    const Icon(Icons.swipe_left_alt, size: 18),
                    const SizedBox(width: 4),
                    const Text(
                      'Geser untuk hapus',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: state.readings.length,
                  itemBuilder: (context, index) {
                    final reading = state.readings[index];
                    return Dismissible(
                      key: ValueKey(reading.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmDelete(context, reading),
                      onDismissed: (_) => _delete(context, reading.id),
                      background: Container(
                        alignment: Alignment.centerRight,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      child: PembacaanTile(
                        pembacaan: reading,
                        trailing: IconButton(
                          tooltip: 'Koreksi nilai',
                          onPressed: () => _edit(context, reading),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
