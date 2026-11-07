import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Confirmation shown when the user switches Asr to Hanafi. Most users are
/// Hanafi by identity and tap it reflexively, not realizing it pushes Asr ~1h
/// later than Diyanet/standard timetables — then report the later Asr as a bug.
/// This dialog explains the consequence up front. Returns true if confirmed.
Future<bool> confirmHanafiAsr(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.madhabHanafiConfirmTitle),
      content: Text(l.madhabHanafiConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l.madhabHanafiConfirmAccept),
        ),
      ],
    ),
  );
  return ok ?? false;
}
