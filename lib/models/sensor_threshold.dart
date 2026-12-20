import 'pembacaan_sensor.dart';

class SensorThreshold {
  const SensorThreshold({required this.waspada, required this.siaga});

  final double waspada;
  final double siaga;

  static const defaults = <JenisSensor, SensorThreshold>{
    JenisSensor.ketinggianAir: SensorThreshold(waspada: 100, siaga: 150),
    JenisSensor.curahHujan: SensorThreshold(waspada: 50, siaga: 100),
    JenisSensor.pergeseranTanah: SensorThreshold(waspada: 5, siaga: 10),
  };
}
