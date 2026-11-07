import Foundation
import AppIntents
import AlarmKit

// Shared between Runner and PrayerWidgetExtension. AlarmKit (iOS 26) lets the
// prayer alarms ring through Silent mode and Focus like the system Clock app,
// with no special entitlement — only the user's one-time AlarmKit consent.
// The widget extension needs these types to render the snooze countdown Live
// Activity; the app needs them to schedule and to run the stop intent.

/// Metadata carried by every prayer alarm. `kind` is the Dart alarm kind
/// (tahajjud / sabah / a PrayerType name) so the countdown view can label it.
@available(iOS 26.0, *)
struct PrayerAlarmMetadata: AlarmMetadata {
  var kind: String
  var title: String
}

/// Shared keys for handing an alarm launch from the stop intent to Dart.
enum PrayerAlarmLaunch {
  /// UserDefaults key the intent writes the ring-screen payload to; the app
  /// bridge hands it to Dart on resume (and immediately, if Dart is running).
  static let pendingPayloadKey = "alarmkit_pending_launch_payload_v1"
  static let notificationName = Notification.Name("DMAlarmKitLaunch")
}

/// Stop intent for alarms whose dismissal requires the walking task. Stopping
/// the system alarm opens the app, which shows the ring screen (it keeps the
/// tone looping in-app until the user has walked the required steps).
@available(iOS 26.0, *)
struct OpenPrayerAlarmIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Open prayer alarm"
  static var description = IntentDescription("Opens the walk-to-dismiss screen.")
  static var openAppWhenRun = true
  static var isDiscoverable = false

  @Parameter(title: "Payload")
  var payload: String

  init() {
    payload = ""
  }

  init(payload: String) {
    self.payload = payload
  }

  func perform() async throws -> some IntentResult {
    UserDefaults.standard.set(payload, forKey: PrayerAlarmLaunch.pendingPayloadKey)
    await MainActor.run {
      NotificationCenter.default.post(
        name: PrayerAlarmLaunch.notificationName,
        object: nil,
        userInfo: ["payload": payload]
      )
    }
    return .result()
  }
}
