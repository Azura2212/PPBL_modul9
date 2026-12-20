import 'package:shared_preferences/shared_preferences.dart';

import '../models/pembacaan_sensor.dart';
import '../models/sensor_threshold.dart';

class PengaturanHelper {
  PengaturanHelper._(this._preferences);

  final SharedPreferences _preferences;

  static Future<PengaturanHelper> create() async {
    return PengaturanHelper._(await SharedPreferences.getInstance());
  }

  String _key(JenisSensor jenis, String level) => 'ambang_${jenis.name}_$level';

  SensorThreshold getThreshold(JenisSensor jenis) {
    final defaults = SensorThreshold.defaults[jenis]!;
    return SensorThreshold(
      waspada:
          _preferences.getDouble(_key(jenis, 'waspada')) ?? defaults.waspada,
      siaga: _preferences.getDouble(_key(jenis, 'siaga')) ?? defaults.siaga,
    );
  }

  Map<JenisSensor, SensorThreshold> getAllThresholds() {
    return {for (final jenis in JenisSensor.values) jenis: getThreshold(jenis)};
  }

  Future<void> saveThreshold(
    JenisSensor jenis,
    SensorThreshold threshold,
  ) async {
    await _preferences.setDouble(_key(jenis, 'waspada'), threshold.waspada);
    await _preferences.setDouble(_key(jenis, 'siaga'), threshold.siaga);
  }
}
