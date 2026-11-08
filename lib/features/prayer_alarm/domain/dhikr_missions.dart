import 'dart:math';

/// One dhikr the "count to stop" mission can ask for.
///
/// The Arabic text and both transliterations are fixed (they are not
/// translations); the meaning is localized in the ARB files under
/// `paDhikrMeaning<id>` and resolved in the presentation layer.
class DhikrMission {
  const DhikrMission({
    required this.id,
    required this.arabic,
    required this.readingTr,
    required this.readingLatin,
    required this.target,
    required this.maxTapsPer10s,
    required this.background,
  });

  /// Stable 1-based id; used for the meaning key and "don't repeat the last
  /// one" bookkeeping. Never renumber.
  final int id;

  /// Fully vowelled Arabic text.
  final String arabic;

  /// Turkish reading (okunuş), shown for the Turkish locale.
  final String readingTr;

  /// Plain Latin transliteration, shown for en/fr/id/ja.
  final String readingLatin;

  /// How many times to say it.
  final int target;

  /// Tap-rate limit: more than this many taps inside any 10-second window
  /// means the user is tapping without saying the words, so the count
  /// resets to zero. Set per dhikr from how long the phrase takes to say
  /// at a brisk pace (≈6 syllables per second), with a little slack.
  final int maxTapsPer10s;

  /// Full-screen background image.
  final String background;
}

/// The sliding window the tap-rate limit is measured over.
const Duration kDhikrRateWindow = Duration(seconds: 10);

const String _bg = 'assets/images/dhikr';

/// The ten dhikr the mission picks from (Osman's list, 2026-11-07).
const List<DhikrMission> kDhikrMissions = [
  DhikrMission(
    id: 1,
    arabic: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ سُبْحَانَ اللّٰهِ الْعَظِيمِ',
    readingTr: "Sübhânallâhi ve bi-hamdihî, sübhânallâhi'l-azîm",
    readingLatin: "Subhanallahi wa bihamdihi, subhanallahil-'azim",
    target: 33,
    maxTapsPer10s: 4,
    background: '$_bg/dhikr_01.jpg',
  ),
  DhikrMission(
    id: 2,
    arabic: 'لَا إِلٰهَ إِلَّا أَنْتَ سُبْحَانَكَ '
        'إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    readingTr: "Lâ ilâhe illâ ente sübhâneke innî küntü mine'z-zâlimîn",
    readingLatin: 'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
    target: 33,
    maxTapsPer10s: 4,
    background: '$_bg/dhikr_02.jpg',
  ),
  DhikrMission(
    id: 3,
    arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    readingTr: 'Lâ ilâhe illallah',
    readingLatin: 'La ilaha illallah',
    target: 100,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_03.jpg',
  ),
  DhikrMission(
    id: 4,
    arabic: 'اللّٰهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ',
    readingTr: 'Allâhümme salli alâ seyyidinâ Muhammed',
    readingLatin: 'Allahumma salli ala sayyidina Muhammad',
    target: 100,
    maxTapsPer10s: 5,
    background: '$_bg/dhikr_04.jpg',
  ),
  DhikrMission(
    id: 5,
    arabic: 'أَسْتَغْفِرُ اللّٰهَ',
    readingTr: 'Estağfirullah',
    readingLatin: 'Astaghfirullah',
    target: 100,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_05.jpg',
  ),
  DhikrMission(
    id: 6,
    arabic: 'سُبْحَانَ اللّٰهِ',
    readingTr: 'Sübhânallah',
    readingLatin: 'Subhanallah',
    target: 100,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_06.jpg',
  ),
  DhikrMission(
    id: 7,
    arabic: 'اَلْحَمْدُ لِلّٰهِ',
    readingTr: 'Elhamdülillah',
    readingLatin: 'Alhamdulillah',
    target: 100,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_07.jpg',
  ),
  DhikrMission(
    id: 8,
    arabic: 'اللّٰهُ أَكْبَرُ',
    readingTr: 'Allâhu ekber',
    readingLatin: 'Allahu akbar',
    target: 100,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_08.jpg',
  ),
  DhikrMission(
    id: 9,
    arabic: 'يَا لَطِيفُ',
    readingTr: 'Yâ Latîf',
    readingLatin: 'Ya Latif',
    target: 129,
    maxTapsPer10s: 10,
    background: '$_bg/dhikr_09.jpg',
  ),
  DhikrMission(
    id: 10,
    arabic: 'اَلصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ',
    readingTr: "Es-salâtü hayrun mine'n-nevm",
    readingLatin: 'As-salatu khayrun minan-nawm',
    target: 33,
    maxTapsPer10s: 6,
    background: '$_bg/dhikr_10.jpg',
  ),
];

/// Pick a random dhikr, never the same as [lastId] (so two alarms in a row
/// don't ask for the same one).
DhikrMission pickDhikr(Random random, {int? lastId}) {
  final pool = kDhikrMissions.where((d) => d.id != lastId).toList();
  return pool[random.nextInt(pool.length)];
}

/// Pure tap counter with the anti-mashing rule, kept free of Flutter so it
/// can be unit tested.
class DhikrCounter {
  DhikrCounter(this.dhikr);

  final DhikrMission dhikr;
  final List<DateTime> _recent = [];
  int _count = 0;

  int get count => _count;
  bool get isComplete => _count >= dhikr.target;
  double get progress => (_count / dhikr.target).clamp(0, 1).toDouble();

  /// Register one tap at [now]. Returns [DhikrTapResult.reset] when the tap
  /// broke the rate limit (the count is back to zero), [completed] when it
  /// reached the target, otherwise [counted].
  DhikrTapResult tap(DateTime now) {
    if (isComplete) return DhikrTapResult.completed;
    _recent
      ..add(now)
      ..removeWhere((t) => now.difference(t) >= kDhikrRateWindow);
    if (_recent.length > dhikr.maxTapsPer10s) {
      _recent.clear();
      _count = 0;
      return DhikrTapResult.reset;
    }
    _count++;
    return isComplete ? DhikrTapResult.completed : DhikrTapResult.counted;
  }
}

enum DhikrTapResult { counted, reset, completed }
