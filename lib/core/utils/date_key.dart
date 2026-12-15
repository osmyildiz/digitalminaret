/// Takvim günü anahtarı: 'YYYY-MM-DD'. ISO formatı leksikografik olarak
/// kronolojik sıralanır, bu yüzden DB karşılaştırmalarında güvenle kullanılır.
String dateKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Saat bileşenini atıp yalnızca gün döndürür.
DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// 'YYYY-MM-DD' anahtarını DateTime'a çevirir (gün hassasiyetinde).
DateTime parseDateKey(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Verilen günün içinde bulunduğu ISO haftasının (Pazartesi başlangıçlı)
/// ilk ve son günü.
({DateTime start, DateTime end}) isoWeekRange(DateTime dt) {
  final day = dateOnly(dt);
  final start = day.subtract(Duration(days: day.weekday - 1));
  final end = start.add(const Duration(days: 6));
  return (start: start, end: end);
}
