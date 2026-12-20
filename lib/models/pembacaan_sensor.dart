import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

enum JenisSensor { ketinggianAir, curahHujan, pergeseranTanah }

extension JenisSensorInfo on JenisSensor {
  String get label {
    switch (this) {
      case JenisSensor.ketinggianAir:
        return 'Ketinggian Air';
      case JenisSensor.curahHujan:
        return 'Curah Hujan';
      case JenisSensor.pergeseranTanah:
        return 'Pergeseran Tanah';
    }
  }

  String get unit {
    switch (this) {
      case JenisSensor.ketinggianAir:
        return 'cm';
      case JenisSensor.curahHujan:
        return 'mm/jam';
      case JenisSensor.pergeseranTanah:
        return 'mm';
    }
  }

  IconData get icon {
    switch (this) {
      case JenisSensor.ketinggianAir:
        return Icons.water;
      case JenisSensor.curahHujan:
        return Icons.cloud;
      case JenisSensor.pergeseranTanah:
        return Icons.terrain;
    }
  }
}

@HiveType(typeId: 0)
class PembacaanSensor {
  const PembacaanSensor({
    required this.id,
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
    required this.waktu,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final JenisSensor jenisSensor;

  @HiveField(2)
  final double nilai;

  @HiveField(3)
  final String lokasiPos;

  @HiveField(4)
  final DateTime waktu;

  PembacaanSensor copyWith({double? nilai}) {
    return PembacaanSensor(
      id: id,
      jenisSensor: jenisSensor,
      nilai: nilai ?? this.nilai,
      lokasiPos: lokasiPos,
      waktu: waktu,
    );
  }
}

class PembacaanSensorAdapter extends TypeAdapter<PembacaanSensor> {
  @override
  final int typeId = 0;

  @override
  PembacaanSensor read(BinaryReader reader) {
    final numberOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numberOfFields; i++) reader.readByte(): reader.read(),
    };
    return PembacaanSensor(
      id: fields[0] as String,
      jenisSensor: JenisSensor.values.byName(fields[1] as String),
      nilai: (fields[2] as num).toDouble(),
      lokasiPos: fields[3] as String,
      waktu: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
    );
  }

  @override
  void write(BinaryWriter writer, PembacaanSensor obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.jenisSensor.name)
      ..writeByte(2)
      ..write(obj.nilai)
      ..writeByte(3)
      ..write(obj.lokasiPos)
      ..writeByte(4)
      ..write(obj.waktu.millisecondsSinceEpoch);
  }
}
