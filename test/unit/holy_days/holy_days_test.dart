import 'package:flutter_test/flutter_test.dart';
import 'package:digitalminaret/core/utils/date_key.dart';
import 'package:digitalminaret/features/holy_days/domain/holy_days.dart';

void main() {
  test('veri sıralı ve kimlikler aralıkta', () {
    for (var i = 1; i < holyDays.length; i++) {
      expect(holyDays[i].date.isBefore(holyDays[i - 1].date), isFalse,
          reason: '${holyDays[i]}');
    }
    expect(
      holyDayIdBase + holyDays.length * holyDayLeadDays.length - 1,
      lessThanOrEqualTo(holyDayIdMax),
    );
  });

  test('Diyanet tarihleri doğru haftanın gününe düşüyor', () {
    // Diyanet listesindeki haftanın günleriyle çapraz kontrol.
    final expected = <String, int>{
      '2026-12-10': DateTime.thursday,
      '2027-01-04': DateTime.monday,
      '2027-01-22': DateTime.friday,
      '2027-02-08': DateTime.monday,
      '2027-03-05': DateTime.friday,
      '2027-03-09': DateTime.tuesday,
      '2027-05-16': DateTime.sunday,
      '2027-12-02': DateTime.thursday,
      '2028-01-28': DateTime.friday,
      '2028-02-26': DateTime.saturday,
    };
    expected.forEach((k, wd) {
      expect(parseDateKey(k).weekday, wd, reason: k);
      expect(holyDaysOn(parseDateKey(k)), isNotEmpty, reason: k);
    });
  });

  test('aynı gün üç aylar + Regaib → öne çıkan Regaib', () {
    final p = primaryHolyDayOn(DateTime(2026, 12, 10, 15));
    expect(p!.kind, HolyDayKind.regaib);
    expect(holyDaysOn(DateTime(2026, 12, 10)).length, 2);
    expect(primaryHolyDayOn(DateTime(2026, 12, 11)), isNull);
  });

  test('yaklaşanlar bugünü içerir, gün başına bir tane', () {
    final up = upcomingHolyDays(DateTime(2026, 12, 10, 23), limit: 3);
    expect(up.map((h) => h.kind), [
      HolyDayKind.regaib,
      HolyDayKind.mirac,
      HolyDayKind.berat,
    ]);
    final next = upcomingHolyDays(DateTime(2026, 12, 11), limit: 1).single;
    expect(next.kind, HolyDayKind.mirac);
    expect(daysUntil(DateTime(2026, 12, 11, 22), next), 24);
  });

  test('Miraç: 2 gün önce, 1 gün önce ve o gün, 10:00', () {
    final plan = planHolyDayReminders(now: DateTime(2026, 12, 25, 12));
    expect(plan.map((p) => p.at), [
      DateTime(2027, 1, 2, 10),
      DateTime(2027, 1, 3, 10),
      DateTime(2027, 1, 4, 10),
    ]);
    expect(plan.map((p) => p.daysBefore), [2, 1, 0]);
    expect(plan.every((p) => p.day.kind == HolyDayKind.mirac), isTrue);
    expect(plan.map((p) => p.id).toSet().length, 3);
    expect(
      plan.every((p) => p.id >= holyDayIdBase && p.id <= holyDayIdMax),
      isTrue,
    );
  });

  test('14 günlük pencere ve geçmiş anlar', () {
    // Miraç'ın ilk hatırlatması (2 Ocak) 14 günden uzak.
    expect(planHolyDayReminders(now: DateTime(2026, 12, 11)), isEmpty);
    // 20 Aralık öğlen: 2 ve 3 Ocak pencerede, 4 Ocak dışarıda.
    expect(
      planHolyDayReminders(now: DateTime(2026, 12, 20, 12)).map((p) => p.daysBefore),
      [2, 1],
    );
    // Miraç sabahı 11:00: hepsi geçti.
    expect(planHolyDayReminders(now: DateTime(2027, 1, 4, 11)), isEmpty);
    // Bir gün önce 09:00: "yarın" ve "bu gece" kalır.
    expect(
      planHolyDayReminders(now: DateTime(2027, 1, 3, 9)).map((p) => p.daysBefore),
      [1, 0],
    );
  });

  test('Ramazan sonu: Kadir ve Bayram, sabah başına tek bildirim', () {
    final plan = planHolyDayReminders(now: DateTime(2027, 3, 1), windowDays: 14);
    final mornings = plan.map((p) => p.at).toList();
    expect(mornings.toSet().length, mornings.length);
    expect(
      plan.map((p) => '${p.day.kind.name}:${p.daysBefore}'),
      [
        'kadir:2', // 3 Mart
        'kadir:1', // 4 Mart
        'kadir:0', // 5 Mart
        'eidFitr:2', // 7 Mart
        'eidFitr:1', // 8 Mart
        'eidFitr:0', // 9 Mart
      ],
    );
  });

  test('bütün liste: kimlikler benzersiz ve aralıkta', () {
    final plan = planHolyDayReminders(
      now: DateTime(2026, 12, 1),
      windowDays: 800,
    );
    final ids = plan.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids.every((i) => i >= holyDayIdBase && i <= holyDayIdMax), isTrue);
  });

  test('liste bitince boş döner', () {
    expect(upcomingHolyDays(DateTime(2029, 1, 1)), isEmpty);
    expect(planHolyDayReminders(now: DateTime(2029, 1, 1)), isEmpty);
  });
}
