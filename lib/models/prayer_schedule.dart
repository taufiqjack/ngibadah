import 'package:monggo_sholat/models/prayer_time_model.dart';
import 'package:monggo_sholat/models/shollu_model/jadwal_sholat_model.dart';

enum PrayerKind {
  imsak('Imsak'),
  subuh('Subuh'),
  terbit('Terbit'),
  dhuha('Dhuha'),
  dzuhur('Dzuhur'),
  ashar('Ashar'),
  maghrib('Maghrib'),
  isya("Isya'");

  const PrayerKind(this.label);
  final String label;

  /// The five daily prayers, in order.
  static const obligatory = [subuh, dzuhur, ashar, maghrib, isya];
}

/// One day of prayer times, independent of which API they came from.
class PrayerSchedule {
  /// Times as `HH:mm`. Kinds the source does not provide are absent.
  final Map<PrayerKind, String> times;

  PrayerSchedule(Map<PrayerKind, String?> source)
      : times = {
          for (final e in source.entries)
            if (_clean(e.value) != null) e.key: _clean(e.value)!,
        };

  /// Prefers times for the user's coordinates, else the default city schedule.
  /// Returns null while neither has loaded.
  static PrayerSchedule? from(SholluModel? city, PrayerTimeModel? located) {
    final t = located?.data?.timings;
    if (t != null) {
      return PrayerSchedule({
        PrayerKind.imsak: t.imsak,
        PrayerKind.subuh: t.fajr,
        PrayerKind.terbit: t.sunrise,
        PrayerKind.dzuhur: t.dhuhr,
        PrayerKind.ashar: t.asr,
        PrayerKind.maghrib: t.maghrib,
        PrayerKind.isya: t.isha,
      });
    }
    final j = city?.data?.jadwal;
    if (j == null) return null;
    return PrayerSchedule({
      PrayerKind.imsak: j.imsak,
      PrayerKind.subuh: j.subuh,
      PrayerKind.terbit: j.terbit,
      PrayerKind.dhuha: j.dhuha,
      PrayerKind.dzuhur: j.dzuhur,
      PrayerKind.ashar: j.ashar,
      PrayerKind.maghrib: j.maghrib,
      PrayerKind.isya: j.isya,
    });
  }

  /// The next obligatory prayer after [now], rolling over to tomorrow's Subuh
  /// once Isya' has passed.
  ({PrayerKind kind, Duration remaining})? next(DateTime now) {
    for (var day = 0; day <= 1; day++) {
      for (final kind in PrayerKind.obligatory) {
        final time = times[kind];
        if (time == null) continue;
        final parts = time.split(':').map(int.parse).toList();
        final at =
            DateTime(now.year, now.month, now.day + day, parts[0], parts[1]);
        if (at.isAfter(now)) {
          return (kind: kind, remaining: at.difference(now));
        }
      }
    }
    return null;
  }

  // Some sources append a zone, e.g. "04:12 (WIB)".
  static String? _clean(String? raw) =>
      RegExp(r'\d{1,2}:\d{2}').firstMatch(raw ?? '')?.group(0);
}
