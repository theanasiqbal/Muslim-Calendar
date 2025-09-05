// To parse this JSON data, do
//
//     final prayerTimingsResponse = prayerTimingsResponseFromJson(jsonString);

import 'dart:convert';

PrayerTimingsResponse prayerTimingsResponseFromJson(String str) =>
    PrayerTimingsResponse.fromJson(json.decode(str));

String prayerTimingsResponseToJson(PrayerTimingsResponse data) =>
    json.encode(data.toJson());

class PrayerTimingsResponse {
  int code;
  String status;
  Data data;

  PrayerTimingsResponse({
    required this.code,
    required this.status,
    required this.data,
  });

  factory PrayerTimingsResponse.fromJson(Map<String, dynamic> json) =>
      PrayerTimingsResponse(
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
  PrayerDate date;

  Data({
    required this.timings,
    required this.date,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        timings: Timings.fromJson(json["timings"]),
        date: PrayerDate.fromJson(json["date"]),
      );

  Map<String, dynamic> toJson() => {
        "timings": timings.toJson(),
        "date": date.toJson(),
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

class PrayerDate {
  Hijri hijri;
  Gregorian gregorian;

  PrayerDate({
    required this.hijri,
    required this.gregorian,
  });

  factory PrayerDate.fromJson(Map<String, dynamic> json) => PrayerDate(
        hijri: Hijri.fromJson(json["hijri"]),
        gregorian: Gregorian.fromJson(json["gregorian"]),
      );

  Map<String, dynamic> toJson() => {
        "hijri": hijri.toJson(),
        "gregorian": gregorian.toJson(),
      };
}

class Hijri {
  String day;
  HijriMonth month;
  String year;

  Hijri({
    required this.day,
    required this.month,
    required this.year,
  });

  factory Hijri.fromJson(Map<String, dynamic> json) => Hijri(
        day: json["day"],
        month: HijriMonth.fromJson(json["month"]),
        year: json["year"],
      );

  Map<String, dynamic> toJson() => {
        "day": day,
        "month": month.toJson(),
        "year": year,
      };
}

class Gregorian {
  String day;
  GregorianMonth month;
  String year;

  Gregorian({
    required this.day,
    required this.month,
    required this.year,
  });

  factory Gregorian.fromJson(Map<String, dynamic> json) => Gregorian(
        day: json["day"],
        month: GregorianMonth.fromJson(json["month"]),
        year: json["year"],
      );

  Map<String, dynamic> toJson() => {
        "day": day,
        "month": month.toJson(),
        "year": year,
      };
}

class HijriMonth {
  String en;

  HijriMonth({required this.en});

  factory HijriMonth.fromJson(Map<String, dynamic> json) =>
      HijriMonth(en: json["en"]);

  Map<String, dynamic> toJson() => {
        "en": en,
      };
}

class GregorianMonth {
  String en;

  GregorianMonth({required this.en});

  factory GregorianMonth.fromJson(Map<String, dynamic> json) =>
      GregorianMonth(en: json["en"]);

  Map<String, dynamic> toJson() => {
        "en": en,
      };
}
