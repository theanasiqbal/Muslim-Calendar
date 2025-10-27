// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_times_cache.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PrayerTimesCacheAdapter extends TypeAdapter<PrayerTimesCache> {
  @override
  final int typeId = 0;

  @override
  PrayerTimesCache read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrayerTimesCache(
      monthKey: fields[0] as String,
      dailyTimes: (fields[1] as Map).cast<String, DayPrayerTimes>(),
      fetchedAt: fields[2] as DateTime,
      latitude: fields[3] as double,
      longitude: fields[4] as double,
      conventionId: fields[5] as int,
      schoolOfPractise: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PrayerTimesCache obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.monthKey)
      ..writeByte(1)
      ..write(obj.dailyTimes)
      ..writeByte(2)
      ..write(obj.fetchedAt)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.conventionId)
      ..writeByte(6)
      ..write(obj.schoolOfPractise);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrayerTimesCacheAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DayPrayerTimesAdapter extends TypeAdapter<DayPrayerTimes> {
  @override
  final int typeId = 1;

  @override
  DayPrayerTimes read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DayPrayerTimes(
      fajr: fields[0] as String,
      sunrise: fields[1] as String,
      dhuhr: fields[2] as String,
      asr: fields[3] as String,
      maghrib: fields[4] as String,
      isha: fields[5] as String,
      hijriDay: fields[6] as String,
      hijriMonth: fields[7] as String,
      hijriYear: fields[8] as String,
      gregorianDay: fields[9] as String,
      gregorianMonth: fields[10] as String,
      gregorianYear: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DayPrayerTimes obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.fajr)
      ..writeByte(1)
      ..write(obj.sunrise)
      ..writeByte(2)
      ..write(obj.dhuhr)
      ..writeByte(3)
      ..write(obj.asr)
      ..writeByte(4)
      ..write(obj.maghrib)
      ..writeByte(5)
      ..write(obj.isha)
      ..writeByte(6)
      ..write(obj.hijriDay)
      ..writeByte(7)
      ..write(obj.hijriMonth)
      ..writeByte(8)
      ..write(obj.hijriYear)
      ..writeByte(9)
      ..write(obj.gregorianDay)
      ..writeByte(10)
      ..write(obj.gregorianMonth)
      ..writeByte(11)
      ..write(obj.gregorianYear);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayPrayerTimesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
