/// Dini günler takvimi — cihaza gömülü, ağ yok.
///
/// Kaynak: Diyanet İşleri Başkanlığı, Vakit Hesaplama "Dini Günler" listeleri
/// (2026, 2027, 2028), 2026-12-10'da alındı; ham tablo
/// `docs/dini-gunler-diyanet.md`'de. Kandil satırındaki tarih, AKŞAMI kandil
/// gecesi olan gündür (Diyanet yazımı). 2028 listesindeki "11/12 Ocak" gibi
/// çift tarihlerde ilk gün (akşam) alınmıştır.
///
/// Liste 2028 sonunda biter; sonrası için yeni yılların Diyanet listesi
/// eklenmeli (yoksa kart ve bildirimler sessizce kaybolur).
library;

import '../../../core/utils/date_key.dart';

enum HolyDayKind {
  threeMonths,
  regaib,
  mirac,
  berat,
  ramadanStart,
  kadir,
  eidFitr,
  eidAdha,
  hijriNewYear,
  ashura,
  mevlid,
}

extension HolyDayKindX on HolyDayKind {
  /// Akşamı (gecesi) anılan günler: kandiller ve Kadir Gecesi.
  bool get isNight => switch (this) {
    HolyDayKind.regaib ||
    HolyDayKind.mirac ||
    HolyDayKind.berat ||
    HolyDayKind.kadir ||
    HolyDayKind.mevlid => true,
    _ => false,
  };
}

class HolyDay {
  const HolyDay(this.kind, this.date, this.index);

  final HolyDayKind kind;

  /// Yerel takvim günü (saat 00:00). Gece olaylarında akşamı kandil olan gün.
  final DateTime date;

  /// [holyDays] içindeki sıra; bildirim kimliği bundan türetilir (kararlı).
  final int index;

  @override
  String toString() => 'HolyDay(${kind.name}, ${dateKey(date)})';
}

const _raw = <(String, HolyDayKind)>[
  // 2026 (yalnız Aralık'tan itibaren; öncesi geçti)
  ('2026-12-10', HolyDayKind.threeMonths),
  ('2026-12-10', HolyDayKind.regaib),
  // 2027
  ('2027-01-04', HolyDayKind.mirac),
  ('2027-01-22', HolyDayKind.berat),
  ('2027-02-08', HolyDayKind.ramadanStart),
  ('2027-03-05', HolyDayKind.kadir),
  ('2027-03-09', HolyDayKind.eidFitr),
  ('2027-05-16', HolyDayKind.eidAdha),
  ('2027-06-06', HolyDayKind.hijriNewYear),
  ('2027-06-15', HolyDayKind.ashura),
  ('2027-08-13', HolyDayKind.mevlid),
  ('2027-11-29', HolyDayKind.threeMonths),
  ('2027-12-02', HolyDayKind.regaib),
  ('2027-12-24', HolyDayKind.mirac),
  // 2028
  ('2028-01-11', HolyDayKind.berat),
  ('2028-01-28', HolyDayKind.ramadanStart),
  ('2028-02-22', HolyDayKind.kadir),
  ('2028-02-26', HolyDayKind.eidFitr),
  ('2028-05-05', HolyDayKind.eidAdha),
  ('2028-05-25', HolyDayKind.hijriNewYear),
  ('2028-06-03', HolyDayKind.ashura),
  ('2028-08-02', HolyDayKind.mevlid),
  ('2028-11-18', HolyDayKind.threeMonths),
  ('2028-11-23', HolyDayKind.regaib),
  ('2028-12-13', HolyDayKind.mirac),
  ('2028-12-30', HolyDayKind.berat),
];

final List<HolyDay> holyDays = [
  for (var i = 0; i < _raw.length; i++)
    HolyDay(_raw[i].$2, parseDateKey(_raw[i].$1), i),
];

/// Verilen günün dini günleri (çoğu gün boş). Aynı gün birden fazla olabilir
/// (2026-12-10: üç ayların başı + Regaib).
List<HolyDay> holyDaysOn(DateTime day, {List<HolyDay>? source}) {
  final d = dateOnly(day);
  return [
    for (final h in source ?? holyDays)
      if (h.date == d) h,
  ];
}

/// O günün öne çıkan dini günü: üç ayların başı başka bir günle çakışıyorsa
/// diğeri (ör. Regaib) seçilir.
HolyDay? primaryHolyDayOn(DateTime day, {List<HolyDay>? source}) {
  final list = holyDaysOn(day, source: source);
  if (list.isEmpty) return null;
  return list.firstWhere(
    (h) => h.kind != HolyDayKind.threeMonths,
    orElse: () => list.first,
  );
}

/// Bugünden (dahil) itibaren yaklaşan dini günler, gün başına bir tane
/// (öne çıkan), tarih sırasıyla.
List<HolyDay> upcomingHolyDays(
  DateTime now, {
  int limit = 8,
  List<HolyDay>? source,
}) {
  final today = dateOnly(now);
  final out = <HolyDay>[];
  final seen = <DateTime>{};
  for (final h in source ?? holyDays) {
    if (h.date.isBefore(today) || seen.contains(h.date)) continue;
    seen.add(h.date);
    out.add(primaryHolyDayOn(h.date, source: source)!);
    if (out.length >= limit) break;
  }
  return out;
}

/// Bugünle dini gün arasındaki takvim günü farkı (yaz saatine dayanıklı).
int daysUntil(DateTime now, HolyDay h) {
  final a = DateTime.utc(now.year, now.month, now.day);
  final b = DateTime.utc(h.date.year, h.date.month, h.date.day);
  return b.difference(a).inDays;
}

/// Notification id range (prayer ids stay below 900). Each holy day owns
/// three ids, one per lead day: base + index × 3 + slot.
const int holyDayIdBase = 1100;
const int holyDayIdMax = 1199;

/// Reminders fire 2 days before ("In 2 days: Laylat al-Miraj"), the day
/// before ("Tomorrow: …") and on the day itself ("Tonight: …"), each at
/// [holyDayReminderHour]. The day-of tap opens the app, which shows the
/// full-screen greeting.
const List<int> holyDayLeadDays = [2, 1, 0];
const int holyDayReminderHour = 10;

class PlannedHolyDay {
  const PlannedHolyDay(this.id, this.at, this.day, {this.daysBefore = 0});
  final int id;
  final DateTime at;
  final HolyDay day;

  /// 0 on the day, 1 the day before, 2 two days before.
  final int daysBefore;
}

/// [holyDayLeadDays] gün önce saat [holyDayReminderHour]'da hatırlatmalar;
/// yalnız [windowDays] günlük pencere (CLAUDE.md: tüm yılı kurma). Geçmiş
/// anlar atlanır. Gün başına tek bildirim (öne çıkan dini gün).
List<PlannedHolyDay> planHolyDayReminders({
  required DateTime now,
  int windowDays = 14,
  List<HolyDay>? source,
}) {
  final end = now.add(Duration(days: windowDays));
  final out = <PlannedHolyDay>[];
  final taken = <DateTime>{};
  for (final h in upcomingHolyDays(now, limit: 1000, source: source)) {
    if (h.date.isAfter(end.add(const Duration(days: 3)))) break;
    for (var slot = 0; slot < holyDayLeadDays.length; slot++) {
      final lead = holyDayLeadDays[slot];
      // Calendar arithmetic, so a DST change cannot shift the day.
      final at = DateTime(
        h.date.year,
        h.date.month,
        h.date.day - lead,
        holyDayReminderHour,
      );
      if (!at.isAfter(now) || at.isAfter(end)) continue;
      // One reminder per morning: a day-of greeting wins over a lead
      // reminder for the next holy day (e.g. Kadir → Bayram).
      if (lead > 0 && (source ?? holyDays).any((o) => o.date == dateOnly(at))) {
        continue;
      }
      if (!taken.add(at)) continue;
      final id = holyDayIdBase + h.index * holyDayLeadDays.length + slot;
      if (id > holyDayIdMax) continue;
      out.add(PlannedHolyDay(id, at, h, daysBefore: lead));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// Home's Laylat al-Qadr reminder: from the start of Ramadan's last ten
/// nights up to the night itself. [daysLeft] is 0 on the night (the Kadir
/// day, and after midnight until that morning's [fajrToday]).
({HolyDay day, int daysLeft})? kadirReminder(
  DateTime now, {
  DateTime? fajrToday,
  List<HolyDay>? source,
}) {
  final today = dateOnly(now);
  for (final h in source ?? holyDays) {
    if (h.kind != HolyDayKind.kadir) continue;
    final days = h.date.difference(today).inHours ~/ 24;
    if (days >= 1 && days <= 6) return (day: h, daysLeft: days);
    if (days == 0) return (day: h, daysLeft: 0);
    if (days == -1 && fajrToday != null && now.isBefore(fajrToday)) {
      return (day: h, daysLeft: 0);
    }
  }
  return null;
}
