import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../enums/time_format.dart';

/// Single source of truth for formatting prayer clock times so the user's
/// 12h/24h preference applies everywhere. [TimeFormat.system] follows the
/// device's 24-hour setting via [MediaQueryData.alwaysUse24HourFormat].
String formatClock(BuildContext context, DateTime time, TimeFormat format) {
  final use24 = format == TimeFormat.h24 ||
      (format == TimeFormat.system &&
          (MediaQuery.maybeOf(context)?.alwaysUse24HourFormat ?? false));
  return DateFormat(use24 ? 'HH:mm' : 'h:mm a').format(time);
}
