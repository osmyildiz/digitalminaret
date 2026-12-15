import 'package:digitalminaret/core/enums/prayer_type.dart';
import 'package:digitalminaret/data/services/widget_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final w = WidgetService();
  // 2027-02-20 is 13 Ramadan 1448; 2027-01-20 is in Sha'ban.
  final ramadan = DateTime(2027, 2, 20, 18, 30);
  final shaban = DateTime(2027, 1, 20, 18, 30);

  test('Ramadan: Fajr reads Suhoor, Maghrib reads Iftar', () {
    expect(w.labelFor(PrayerType.fajr, ramadan, 'tr'), 'Sahur');
    expect(w.labelFor(PrayerType.maghrib, ramadan, 'tr'), 'İftar');
    expect(w.labelFor(PrayerType.maghrib, ramadan, 'en'), 'Iftar');
    expect(w.labelFor(PrayerType.fajr, ramadan, 'ar'), 'السحور');
  });

  test('Ramadan leaves the other prayers alone', () {
    final plain = w.labelFor(PrayerType.isha, shaban, 'tr');
    expect(w.labelFor(PrayerType.isha, ramadan, 'tr'), plain);
  });

  test('outside Ramadan the plain names stay', () {
    expect(w.labelFor(PrayerType.maghrib, shaban, 'tr'), isNot('İftar'));
    expect(w.labelFor(PrayerType.fajr, shaban, 'en'), 'Fajr');
  });

  test('unknown locale falls back to English', () {
    expect(w.labelFor(PrayerType.maghrib, ramadan, 'de'), 'Iftar');
  });
}
