import ActivityKit
import AlarmKit
import SwiftUI
import WidgetKit

// Snooze countdown for AlarmKit prayer alarms. When the user taps "Snooze"
// on a ringing alarm, AlarmKit switches it to countdown mode and shows this
// Live Activity on the Lock Screen / Dynamic Island until it rings again.
// PrayerAlarmMetadata lives in ios/Shared/PrayerAlarmShared.swift (member of
// both Runner and this extension).

private enum AlarmActivityTheme {
  static let gold = Color(red: 1.0, green: 0.88, blue: 0.62)
  static let muted = Color.white.opacity(0.72)
  static let background = Color(red: 7/255, green: 19/255, blue: 48/255)
}

struct PrayerAlarmLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: AlarmAttributes<PrayerAlarmMetadata>.self) { context in
      HStack(spacing: 12) {
        Image(systemName: "alarm.fill")
          .font(.title2)
          .foregroundColor(AlarmActivityTheme.gold)
        VStack(alignment: .leading, spacing: 2) {
          Text(alarmTitle(context.attributes))
            .font(.headline)
            .foregroundColor(.white)
          AlarmStatusLine(state: context.state)
            .font(.subheadline)
            .foregroundColor(AlarmActivityTheme.muted)
        }
        Spacer()
        AlarmCountdownText(state: context.state)
          .font(.system(size: 34, weight: .semibold, design: .rounded))
          .foregroundColor(AlarmActivityTheme.gold)
      }
      .padding(16)
      .activityBackgroundTint(AlarmActivityTheme.background)
      .activitySystemActionForegroundColor(AlarmActivityTheme.gold)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "alarm.fill")
            .foregroundColor(AlarmActivityTheme.gold)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(alarmTitle(context.attributes))
            .font(.headline)
        }
        DynamicIslandExpandedRegion(.trailing) {
          AlarmCountdownText(state: context.state)
            .font(.title3.monospacedDigit())
            .foregroundColor(AlarmActivityTheme.gold)
        }
      } compactLeading: {
        Image(systemName: "alarm.fill")
          .foregroundColor(AlarmActivityTheme.gold)
      } compactTrailing: {
        AlarmCountdownText(state: context.state)
          .font(.caption.monospacedDigit())
          .frame(maxWidth: 44)
          .foregroundColor(AlarmActivityTheme.gold)
      } minimal: {
        Image(systemName: "alarm.fill")
          .foregroundColor(AlarmActivityTheme.gold)
      }
    }
  }

  private func alarmTitle(_ attributes: AlarmAttributes<PrayerAlarmMetadata>) -> String {
    let title = attributes.metadata?.title ?? ""
    return title.isEmpty ? "Digital Minaret" : title
  }
}

private struct AlarmCountdownText: View {
  let state: AlarmPresentationState

  var body: some View {
    switch state.mode {
    case .countdown(let countdown):
      Text(timerInterval: Date.now...countdown.fireDate, countsDown: true)
        .multilineTextAlignment(.trailing)
    case .paused(let paused):
      let remaining = max(0, paused.totalCountdownDuration - paused.previouslyElapsedDuration)
      Text(Duration.seconds(remaining).formatted(.time(pattern: .minuteSecond)))
    default:
      Image(systemName: "bell.and.waves.left.and.right.fill")
    }
  }
}

private struct AlarmStatusLine: View {
  let state: AlarmPresentationState

  var body: some View {
    switch state.mode {
    case .countdown(let countdown):
      Text(countdown.fireDate, style: .time)
    case .paused:
      Image(systemName: "pause.fill")
    default:
      Image(systemName: "bell.fill")
    }
  }
}
