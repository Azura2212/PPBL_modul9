import 'dart:io';

import 'package:aiot_peringatan_dini_hive/cubit/sensor_cubit.dart';
import 'package:aiot_peringatan_dini_hive/helpers/pengaturan_helper.dart';
import 'package:aiot_peringatan_dini_hive/models/pembacaan_sensor.dart';
import 'package:aiot_peringatan_dini_hive/models/sensor_threshold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory directory;
  late Box<PembacaanSensor> box;
  late PengaturanHelper settings;
  late SensorCubit cubit;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('aiot_hive_test_');
    Hive.init(directory.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }
    box = await Hive.openBox<PembacaanSensor>('pembacaanSensorBox');
    SharedPreferences.setMockInitialValues({});
    settings = await PengaturanHelper.create();
    cubit = SensorCubit(box: box, pengaturanHelper: settings);
    await cubit.load();
  });

  tearDown(() async {
    await cubit.close();
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('saves, sorts, corrects and deletes readings independently', () async {
    await cubit.addReading(
      jenisSensor: JenisSensor.ketinggianAir,
      nilai: 72,
      lokasiPos: 'Pos Sungai',
    );
    await cubit.addReading(
      jenisSensor: JenisSensor.curahHujan,
      nilai: 24,
      lokasiPos: 'Pos Hujan',
    );

    final newest = cubit.state.readings.first;
    final older = cubit.state.readings.last;
    expect(newest.jenisSensor, JenisSensor.curahHujan);
    expect(cubit.state.readings, hasLength(2));

    await cubit.updateReading(older.id, 88);
    expect(box.get(older.id)?.nilai, 88);
    expect(box.get(newest.id)?.nilai, 24);

    await cubit.deleteReading(older.id);
    expect(box.get(older.id), isNull);
    expect(cubit.state.readings.single.id, newest.id);
  });

  test('persists custom thresholds in preferences', () async {
    const threshold = SensorThreshold(waspada: 110, siaga: 175);
    await cubit.saveThresholds({JenisSensor.ketinggianAir: threshold});

    final reloaded = await PengaturanHelper.create();
    expect(
      reloaded.getThreshold(JenisSensor.ketinggianAir).waspada,
      threshold.waspada,
    );
    expect(
      reloaded.getThreshold(JenisSensor.ketinggianAir).siaga,
      threshold.siaga,
    );
  });

  test('restores a reading from the Hive box after reopening it', () async {
    await cubit.addReading(
      jenisSensor: JenisSensor.pergeseranTanah,
      nilai: 3.5,
      lokasiPos: 'Pos Lereng',
    );
    final saved = cubit.state.readings.single;

    await box.close();
    box = await Hive.openBox<PembacaanSensor>('pembacaanSensorBox');
    final restored = box.get(saved.id);

    expect(restored?.jenisSensor, JenisSensor.pergeseranTanah);
    expect(restored?.nilai, 3.5);
    expect(restored?.lokasiPos, 'Pos Lereng');
    expect(
      restored?.waktu.millisecondsSinceEpoch,
      saved.waktu.millisecondsSinceEpoch,
    );
  });
}
