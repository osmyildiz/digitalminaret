import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/holy_days.dart';

String holyDayName(AppLocalizations l10n, HolyDayKind k) => switch (k) {
  HolyDayKind.threeMonths => l10n.holyDayThreeMonths,
  HolyDayKind.regaib => l10n.holyDayRegaib,
  HolyDayKind.mirac => l10n.holyDayMirac,
  HolyDayKind.berat => l10n.holyDayBerat,
  HolyDayKind.ramadanStart => l10n.holyDayRamadanStart,
  HolyDayKind.kadir => l10n.holyDayKadir,
  HolyDayKind.eidFitr => l10n.holyDayEidFitr,
  HolyDayKind.eidAdha => l10n.holyDayEidAdha,
  HolyDayKind.hijriNewYear => l10n.holyDayHijriNewYear,
  HolyDayKind.ashura => l10n.holyDayAshura,
  HolyDayKind.mevlid => l10n.holyDayMevlid,
};

String holyDayGreeting(AppLocalizations l10n, HolyDayKind k) => switch (k) {
  HolyDayKind.regaib ||
  HolyDayKind.mirac ||
  HolyDayKind.berat ||
  HolyDayKind.mevlid => l10n.holyDayGreetKandil,
  HolyDayKind.kadir => l10n.holyDayGreetKadir,
  HolyDayKind.ramadanStart => l10n.holyDayGreetRamadan,
  HolyDayKind.eidFitr || HolyDayKind.eidAdha => l10n.holyDayGreetEid,
  HolyDayKind.hijriNewYear => l10n.holyDayGreetNewYear,
  HolyDayKind.ashura => l10n.holyDayGreetAshura,
  HolyDayKind.threeMonths => l10n.holyDayGreetThreeMonths,
};

/// "4 Ocak Pazartesi gecesi" / "Monday, January 4, evening".
String holyDayWhen(AppLocalizations l10n, HolyDay h) {
  final date = DateFormat.MMMMEEEEd(l10n.localeName).format(h.date);
  return h.kind.isNight ? l10n.holyDayNightOf(date) : date;
}
