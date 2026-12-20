import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../helpers/pengaturan_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor_threshold.dart';
import 'sensor_state.dart';

class SensorCubit extends Cubit<SensorState> {
  SensorCubit({required this.box, required this.pengaturanHelper})
    : super(const SensorState());

  final Box<PembacaanSensor> box;
  final PengaturanHelper pengaturanHelper;
  final Uuid _uuid = const Uuid();

  Future<void> load() async {
    emit(
      state.copyWith(
        isLoading: true,
        thresholds: pengaturanHelper.getAllThresholds(),
        clearError: true,
      ),
    );
    try {
      emit(
        state.copyWith(
          isLoading: false,
          readings: _sortedReadings(),
          thresholds: pengaturanHelper.getAllThresholds(),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Gagal memuat data: $error',
        ),
      );
      rethrow;
    }
  }

  List<PembacaanSensor> _sortedReadings() {
    final readings = box.values.toList()
      ..sort((a, b) => b.waktu.compareTo(a.waktu));
    return readings;
  }

  Future<void> addReading({
    required JenisSensor jenisSensor,
    required double nilai,
    required String lokasiPos,
  }) async {
    final reading = PembacaanSensor(
      id: _uuid.v4(),
      jenisSensor: jenisSensor,
      nilai: nilai,
      lokasiPos: lokasiPos.trim(),
      waktu: DateTime.now(),
    );
    try {
      await box.put(reading.id, reading);
      emit(state.copyWith(readings: _sortedReadings(), clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal menyimpan pembacaan: $error'));
      rethrow;
    }
  }

  Future<void> updateReading(String id, double nilai) async {
    final reading = box.get(id);
    if (reading == null) {
      throw StateError('Pembacaan tidak ditemukan.');
    }
    try {
      await box.put(id, reading.copyWith(nilai: nilai));
      emit(state.copyWith(readings: _sortedReadings(), clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal mengoreksi pembacaan: $error'));
      rethrow;
    }
  }

  Future<void> deleteReading(String id) async {
    try {
      await box.delete(id);
      emit(state.copyWith(readings: _sortedReadings(), clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal menghapus pembacaan: $error'));
      rethrow;
    }
  }

  Future<void> saveThresholds(
    Map<JenisSensor, SensorThreshold> thresholds,
  ) async {
    try {
      for (final entry in thresholds.entries) {
        await pengaturanHelper.saveThreshold(entry.key, entry.value);
      }
      emit(state.copyWith(thresholds: pengaturanHelper.getAllThresholds()));
    } catch (error) {
      emit(
        state.copyWith(errorMessage: 'Gagal menyimpan ambang batas: $error'),
      );
      rethrow;
    }
  }

  Future<void> addSimulatedReading() async {
    final random = Random();
    final jenis = JenisSensor.values[random.nextInt(JenisSensor.values.length)];
    final maximum = pengaturanHelper.getThreshold(jenis).siaga * 1.15;
    final value = (random.nextDouble() * maximum * 100).roundToDouble() / 100;
    const locations = [
      'Pos Sungai Utara',
      'Pos Bendungan',
      'Pos Lereng Timur',
      'Pos Curah Hujan 01',
    ];
    await addReading(
      jenisSensor: jenis,
      nilai: value,
      lokasiPos: locations[random.nextInt(locations.length)],
    );
  }
}
