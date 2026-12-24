import 'package:flutter_test/flutter_test.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';

void main() {
  final schedule = PrayerSchedule({
    PrayerKind.imsak: '03:43',
    PrayerKind.subuh: '03:53 (WIB)',
    PrayerKind.dhuha: null,
    PrayerKind.dzuhur: '11:20',
    PrayerKind.ashar: '14:21',
    PrayerKind.maghrib: '17:26',
    PrayerKind.isya: '18:34',
  });

  test('normalises times and drops missing ones', () {
    expect(schedule.times[PrayerKind.subuh], '03:53');
    expect(schedule.times.containsKey(PrayerKind.dhuha), isFalse);
  });

  test('finds the next prayer today', () {
    final next = schedule.next(DateTime(2026, 1, 5, 17, 21))!;
    expect(next.kind, PrayerKind.maghrib);
    expect(next.remaining, const Duration(minutes: 5));
  });

  test('skips a prayer whose time is exactly now', () {
    expect(schedule.next(DateTime(2026, 1, 5, 11, 20))!.kind, PrayerKind.ashar);
  });

  test("rolls over to tomorrow's Subuh after Isya'", () {
    final next = schedule.next(DateTime(2026, 1, 31, 23))!;
    expect(next.kind, PrayerKind.subuh);
    expect(next.remaining, const Duration(hours: 4, minutes: 53));
  });

  test('is null until a source has loaded', () {
    expect(PrayerSchedule.from(null, null), isNull);
  });
}
