// To parse this JSON data, do
//
//     final prayerTimingsResponse = prayerTimingsResponseFromJson(jsonString);

import 'dart:convert';

PrayerTimingsResponse prayerTimingsResponseFromJson(String str) => PrayerTimingsResponse.fromJson(json.decode(str));

String prayerTimingsResponseToJson(PrayerTimingsResponse data) => json.encode(data.toJson());

class PrayerTimingsResponse {
  int code;
  String status;
  Data data;

  PrayerTimingsResponse({
    required this.code,
    required this.status,
    required this.data,
  });

  factory PrayerTimingsResponse.fromJson(Map<String, dynamic> json) => PrayerTimingsResponse(
    code: json["code"],
    status: json["status"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "code": code,
    "status": status,
    "data": data.toJson(),
  };
}

class Data {
  Timings timings;

  Data({
    required this.timings,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    timings: Timings.fromJson(json["timings"]),
  );

  Map<String, dynamic> toJson() => {
    "timings": timings.toJson(),
  };
}

class Timings {
  String fajr;
  String sunrise;
  String dhuhr;
  String asr;
  String sunset;
  String maghrib;
  String isha;
  String imsak;
  String midnight;
  String firstthird;
  String lastthird;

  Timings({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.sunset,
    required this.maghrib,
    required this.isha,
    required this.imsak,
    required this.midnight,
    required this.firstthird,
    required this.lastthird,
  });

  factory Timings.fromJson(Map<String, dynamic> json) => Timings(
    fajr: json["Fajr"],
    sunrise: json["Sunrise"],
    dhuhr: json["Dhuhr"],
    asr: json["Asr"],
    sunset: json["Sunset"],
    maghrib: json["Maghrib"],
    isha: json["Isha"],
    imsak: json["Imsak"],
    midnight: json["Midnight"],
    firstthird: json["Firstthird"],
    lastthird: json["Lastthird"],
  );

  Map<String, dynamic> toJson() => {
    "Fajr": fajr,
    "Sunrise": sunrise,
    "Dhuhr": dhuhr,
    "Asr": asr,
    "Sunset": sunset,
    "Maghrib": maghrib,
    "Isha": isha,
    "Imsak": imsak,
    "Midnight": midnight,
    "Firstthird": firstthird,
    "Lastthird": lastthird,
  };
}
