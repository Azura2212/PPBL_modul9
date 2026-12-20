import '../models/pembacaan_sensor.dart';
import '../models/sensor_threshold.dart';

class SensorState {
  const SensorState({
    this.isLoading = true,
    this.readings = const [],
    this.thresholds = const {},
    this.errorMessage,
  });

  final bool isLoading;
  final List<PembacaanSensor> readings;
  final Map<JenisSensor, SensorThreshold> thresholds;
  final String? errorMessage;

  SensorState copyWith({
    bool? isLoading,
    List<PembacaanSensor>? readings,
    Map<JenisSensor, SensorThreshold>? thresholds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SensorState(
      isLoading: isLoading ?? this.isLoading,
      readings: readings ?? this.readings,
      thresholds: thresholds ?? this.thresholds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
