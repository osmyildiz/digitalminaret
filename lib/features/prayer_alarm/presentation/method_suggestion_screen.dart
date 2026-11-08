import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import 'alarm_theme.dart';

/// What sort of wake-up method the user is suggesting. The English name is
/// what lands in the mail, so suggestions can be sorted in any language.
enum SuggestionKind { task, sound, habit, other }

/// Build the mailto link for a suggestion. Kept pure so it can be tested.
///
/// The subject is fixed English ("[Digital Minaret] Wake method: …") so the
/// inbox can filter on it whatever language the app is in.
Uri buildSuggestionMailUri({
  required String method,
  required SuggestionKind kind,
  String details = '',
  String name = '',
  String platform = '',
  String locale = '',
}) {
  final m = method.trim();
  final subject = '[Digital Minaret] Wake method: $m';
  final lines = <String>[
    'Method: $m',
    'Category: ${kind.name}',
    if (details.trim().isNotEmpty) 'Details: ${details.trim()}',
    if (name.trim().isNotEmpty) 'Name: ${name.trim()}',
    '---',
    'App: Digital Minaret · $platform · $locale',
  ];
  return Uri(
    scheme: 'mailto',
    path: AppConstants.feedbackEmail,
    query: 'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(lines.join('\n'))}',
  );
}

/// "Suggest a method for waking up for prayer" form. Sending opens the
/// user's mail app with everything filled in (no backend needed).
class MethodSuggestionScreen extends StatefulWidget {
  const MethodSuggestionScreen({super.key});

  @override
  State<MethodSuggestionScreen> createState() =>
      _MethodSuggestionScreenState();
}

class _MethodSuggestionScreenState extends State<MethodSuggestionScreen> {
  final _method = TextEditingController();
  final _details = TextEditingController();
  final _name = TextEditingController();
  SuggestionKind _kind = SuggestionKind.task;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _method.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _method.dispose();
    _details.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _canSend => _method.text.trim().isNotEmpty;

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final uri = buildSuggestionMailUri(
      method: _method.text,
      kind: _kind,
      details: _details.text,
      name: _name.text,
      platform: defaultTargetPlatform.name,
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    final messenger = ScaffoldMessenger.of(context);
    final failMessage = _l10n.mailCouldNotBeOpened;
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(alarmSnackBar(failMessage));
  }

  String _kindLabel(SuggestionKind k) => switch (k) {
        SuggestionKind.task => _l10n.paSuggestKindTask,
        SuggestionKind.sound => _l10n.paSuggestKindSound,
        SuggestionKind.habit => _l10n.paSuggestKindHabit,
        SuggestionKind.other => _l10n.paSuggestKindOther,
      };

  IconData _kindIcon(SuggestionKind k) => switch (k) {
        SuggestionKind.task => Icons.task_alt_rounded,
        SuggestionKind.sound => Icons.graphic_eq_rounded,
        SuggestionKind.habit => Icons.self_improvement_rounded,
        SuggestionKind.other => Icons.more_horiz_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return AlarmScaffold(
      title: _l10n.paSuggestTitle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            _intro(),
            const SizedBox(height: 18),
            AlarmGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionLabel(_l10n.paSuggestKindLabel),
                  const SizedBox(height: 10),
                  _kindChips(),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _method,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    style: _fieldStyle(),
                    cursorColor: kAlarmGold,
                    decoration: _decoration(
                      _l10n.paSuggestMethodLabel,
                      hint: _l10n.paSuggestMethodHint,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _details,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    style: _fieldStyle(),
                    cursorColor: kAlarmGold,
                    decoration: _decoration(_l10n.paSuggestDetailsLabel),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    style: _fieldStyle(),
                    cursorColor: kAlarmGold,
                    decoration: _decoration(_l10n.paSuggestNameLabel),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _canSend ? _send : null,
              icon: const Icon(Icons.send_rounded, size: 20),
              label: Text(
                _l10n.paSuggestSend,
                style: GoogleFonts.manrope(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: kAlarmGold,
                foregroundColor: const Color(0xFF111623),
                disabledBackgroundColor: kAlarmGold.withValues(alpha: 0.18),
                disabledForegroundColor: kAlarmTextFaint,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.mail_outline_rounded,
                      color: kAlarmTextFaint, size: 14),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _l10n.paSuggestNote,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      color: kAlarmTextFaint,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kAlarmGold.withValues(alpha: 0.12),
            border: Border.all(color: kAlarmGold.withValues(alpha: 0.40)),
          ),
          child: const Icon(Icons.tips_and_updates_rounded,
              color: kAlarmGold, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            _l10n.paSuggestIntro,
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: 14.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.manrope(
          color: kAlarmGold,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      );

  Widget _kindChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final k in SuggestionKind.values) _chip(k),
      ],
    );
  }

  Widget _chip(SuggestionKind k) {
    final selected = _kind == k;
    return InkWell(
      onTap: () => setState(() => _kind = k),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? kAlarmGold.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.85)
                : kAlarmGold.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_kindIcon(k),
                size: 16, color: selected ? kAlarmGold : kAlarmTextDim),
            const SizedBox(width: 6),
            Text(
              _kindLabel(k),
              style: GoogleFonts.manrope(
                color: selected ? kAlarmGoldBright : kAlarmTextDim,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _fieldStyle() => GoogleFonts.manrope(
        color: kAlarmText,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      );

  InputDecoration _decoration(String label, {String? hint}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.manrope(color: kAlarmTextDim, fontSize: 14),
      floatingLabelStyle: GoogleFonts.manrope(color: kAlarmGold, fontSize: 14),
      hintStyle: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 14),
      counterStyle: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 11),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: border(kAlarmGold.withValues(alpha: 0.30)),
      enabledBorder: border(kAlarmGold.withValues(alpha: 0.30)),
      focusedBorder: border(kAlarmGold, 1.2),
    );
  }
}
