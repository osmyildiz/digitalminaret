import 'package:digitalminaret/features/prayer_alarm/presentation/method_suggestion_screen.dart';
import 'package:digitalminaret/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('send button is enabled only when a method is typed',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MethodSuggestionScreen(),
    ));
    await tester.pump();

    FilledButton button() =>
        tester.widget<FilledButton>(find.byWidgetPredicate(
            (w) => w is FilledButton));

    expect(button().onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.pump();
    expect(button().onPressed, isNull, reason: 'blank is not a method');

    await tester.enterText(
        find.byType(TextField).first, 'Make wudu before stopping the alarm');
    await tester.pump();
    expect(button().onPressed, isNotNull);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();
    expect(button().onPressed, isNull);
  });
}
