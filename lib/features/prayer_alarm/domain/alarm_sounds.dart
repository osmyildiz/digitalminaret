import '../../../l10n/app_localizations.dart';

/// The bundled alarm tones the user can choose from. Each tone ships three
/// ways so it can play in every context with the same id:
///   - Flutter asset  (`assets/audio/<id>.wav`) — the in-app ring screen loop
///   - Android raw     (`res/raw/<id>.wav`)      — the notification channel sound
///   - iOS Library/Sounds (`<id>.wav`)           — the notification sound
///
/// System ringtones aren't usable here: iOS sandboxes them entirely, and a
/// cross-platform picker over them isn't feasible — so we curate our own.
class AlarmSound {
  const AlarmSound({required this.id});

  final String id;

  /// Display name in the app language.
  String label(AppLocalizations l10n) => switch (id) {
        'alarm_chime' => l10n.paSoundChime,
        'alarm_pulse' => l10n.paSoundPulse,
        'alarm_marimba' => l10n.paSoundMarimba,
        'alarm_digital' => l10n.paSoundDigital,
        'alarm_kalimba' => l10n.paSoundKalimba,
        'alarm_harp' => l10n.paSoundHarp,
        'alarm_birdsong' => l10n.paSoundBirdsong,
        'alarm_gentle' => l10n.paSoundGentle,
        'alarm_ripple' => l10n.paSoundRipple,
        'alarm_loud' => l10n.paSoundLoud,
        _ => l10n.paSoundClassic,
      };

  String get assetPath => 'assets/audio/$id.wav';

  /// Android raw resource name (no extension).
  String get androidRaw => id;

  /// iOS sound filename under Library/Sounds.
  String get iosFileName => '$id.wav';
}

const List<AlarmSound> kAlarmSounds = [
  AlarmSound(id: 'alarm_classic'),
  AlarmSound(id: 'alarm_chime'),
  AlarmSound(id: 'alarm_pulse'),
  AlarmSound(id: 'alarm_marimba'),
  AlarmSound(id: 'alarm_digital'),
  AlarmSound(id: 'alarm_kalimba'),
  AlarmSound(id: 'alarm_harp'),
  AlarmSound(id: 'alarm_birdsong'),
  AlarmSound(id: 'alarm_gentle'),
  AlarmSound(id: 'alarm_ripple'),
  AlarmSound(id: 'alarm_loud'),
];

const String kDefaultAlarmSoundId = 'alarm_classic';

AlarmSound alarmSoundById(String? id) => kAlarmSounds.firstWhere(
      (s) => s.id == id,
      orElse: () => kAlarmSounds.first,
    );
