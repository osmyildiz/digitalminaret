import Flutter
import UIKit
import flutter_local_notifications
import UserNotifications
import ActivityKit
import BackgroundTasks
import AlarmKit
import SwiftUI

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let pendingTapPayloadKey = "pending_notification_tap_payload_v1"
  private static let liveActivityChannelName = "com.osmyildiz.digitalminaret/live_activity"
  private static let liveActivityRefreshIdentifier =
    "com.osmyildiz.digitalminaret.liveactivity_refresh"
  // BGProcessingTask companion to the BGAppRefreshTask above. iOS treats
  // these as separate task pools and may run one even when it skips the
  // other; registering both maximises the chance of getting at least one
  // background refresh overnight, when most users have the phone idle
  // and on a charger (matches BGProcessingTask's preferred conditions).
  private static let liveActivityOvernightIdentifier =
    "com.osmyildiz.digitalminaret.liveactivity_overnight"
  // Retained so ARC doesn't release the channel — FlutterMethodChannel
  // holds its handler weakly via the binary messenger.
  private static var retainedLiveActivityChannel: FlutterMethodChannel?
  private static let alarmKitChannelName = "com.osmyildiz.digitalminaret/alarmkit"
  private static var retainedAlarmKitChannel: FlutterMethodChannel?
  private static var retainedSinkBridge: SinkMissionBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    UNUserNotificationCenter.current().delegate = self

    // BGTaskScheduler.register MUST be called synchronously before
    // didFinishLaunchingWithOptions returns, otherwise the system never
    // delivers the scheduled task. The actual scheduling happens on
    // backgrounding.
    if #available(iOS 16.1, *) {
      BGTaskScheduler.shared.register(
        forTaskWithIdentifier: Self.liveActivityRefreshIdentifier,
        using: nil
      ) { task in
        self.handleLiveActivityRefresh(task: task as! BGAppRefreshTask)
      }
      BGTaskScheduler.shared.register(
        forTaskWithIdentifier: Self.liveActivityOvernightIdentifier,
        using: nil
      ) { task in
        self.handleLiveActivityOvernight(task: task as! BGProcessingTask)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func applicationDidEnterBackground(_ application: UIApplication) {
    super.applicationDidEnterBackground(application)
    if #available(iOS 16.1, *) {
      scheduleLiveActivityRefresh()
      scheduleLiveActivityOvernight()
    }
  }

  // Implicit-engine pattern: this fires AFTER the Flutter engine is
  // created and BEFORE Dart code runs, which is the only window where
  // the binaryMessenger exists AND no Dart-side `MissingPluginException`
  // can be thrown yet. Registering the MethodChannel here closes the
  // race window we hit when binding inside didFinishLaunching (the root
  // view controller is nil at that point).
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DigitalMinaretLiveActivity") {
      registerLiveActivityChannel(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DigitalMinaretAlarmKit") {
      registerAlarmKitChannel(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DigitalMinaretSink") {
      Self.retainedSinkBridge = SinkMissionBridge(messenger: registrar.messenger())
    }
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let payload = response.notification.request.content.userInfo["payload"] as? String,
       !payload.isEmpty {
      let defaults = UserDefaults.standard
      defaults.set(payload, forKey: pendingTapPayloadKey)
      defaults.set(payload, forKey: "flutter.\(pendingTapPayloadKey)")
    }
    super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
  }

  // MARK: - Live Activity bridge

  private func registerLiveActivityChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: AppDelegate.liveActivityChannelName,
      binaryMessenger: messenger
    )
    Self.retainedLiveActivityChannel = channel

    channel.setMethodCallHandler { [weak self] call, result in
      guard #available(iOS 16.1, *) else {
        result(FlutterError(
          code: "UNSUPPORTED",
          message: "Live Activities require iOS 16.1+",
          details: nil
        ))
        return
      }
      switch call.method {
      case "isSupported":
        result(self?.liveActivitiesEnabled() ?? false)
      case "start":
        self?.startLiveActivity(arguments: call.arguments, result: result)
      case "update":
        self?.updateLiveActivity(arguments: call.arguments, result: result)
      case "end":
        self?.endLiveActivity(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  @available(iOS 16.1, *)
  private func liveActivitiesEnabled() -> Bool {
    ActivityAuthorizationInfo().areActivitiesEnabled
  }

  /// Activities still updateable by the app. iOS keeps system-ended /
  /// user-dismissed activities in `Activity.activities` for hours after
  /// they stop being visible; without filtering, the start/update path
  /// would call `update(...)` on a dead activity (silent no-op) and
  /// never recreate a visible one — that's what made the Live Activity
  /// "disappear" overnight until the user toggled the setting off/on.
  @available(iOS 16.1, *)
  private func liveActivities() -> [Activity<PrayerActivityAttributes>] {
    Activity<PrayerActivityAttributes>.activities.filter {
      $0.activityState != .ended && $0.activityState != .dismissed
    }
  }

  @available(iOS 16.1, *)
  private func startLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
    guard liveActivitiesEnabled() else {
      result(FlutterError(
        code: "PERMISSION_DENIED",
        message: "User disabled Live Activities for this app",
        details: nil
      ))
      return
    }
    guard let state = decodeContentState(arguments) else {
      result(FlutterError(code: "BAD_ARGS", message: "Invalid state payload", details: nil))
      return
    }

    let stale = nextPrayerDate(state)

    // If a live (non-ended/dismissed) activity already exists, update
    // instead of creating a duplicate. Filtering by activityState here
    // is what lets the app recreate the activity after iOS auto-ends it
    // (e.g. the 8h-no-update staleness limit) without the user having
    // to toggle the setting off and on.
    if let existing = liveActivities().first {
      Task {
        if #available(iOS 16.2, *) {
          await existing.update(
            ActivityContent(state: state, staleDate: stale)
          )
        } else {
          await existing.update(using: state)
        }
        await MainActor.run { result(existing.id) }
      }
      return
    }

    // No updateable activity → we're about to create a fresh one. But
    // iOS keeps .ended / .dismissed activities visible on the lock
    // screen for up to ~4h after they finish (default dismissal
    // policy), which is exactly what produced the "two Live Activities
    // stacked at morning" bug: the overnight one auto-ended due to
    // staleness, stayed pinned to the lock screen, and the fresh
    // morning activity drew a second card right next to it. Walk the
    // unfiltered activity list and force-dismiss any leftovers BEFORE
    // requesting the new one so only one card is ever visible.
    let leftovers = Activity<PrayerActivityAttributes>.activities
    let pendingDismissals: [Activity<PrayerActivityAttributes>] = leftovers.filter {
      $0.activityState == .ended || $0.activityState == .dismissed
    }

    Task {
      for leftover in pendingDismissals {
        await leftover.end(dismissalPolicy: .immediate)
      }
      do {
        let attrs = PrayerActivityAttributes(widgetKind: "PrayerLiveActivity")
        let activity: Activity<PrayerActivityAttributes>
        if #available(iOS 16.2, *) {
          activity = try Activity<PrayerActivityAttributes>.request(
            attributes: attrs,
            content: ActivityContent(state: state, staleDate: stale),
            pushType: nil
          )
        } else {
          activity = try Activity<PrayerActivityAttributes>.request(
            attributes: attrs,
            contentState: state,
            pushType: nil
          )
        }
        await MainActor.run { result(activity.id) }
      } catch {
        await MainActor.run {
          result(FlutterError(
            code: "START_FAILED",
            message: "ActivityKit refused the request: \(error.localizedDescription)",
            details: nil
          ))
        }
      }
    }
  }

  @available(iOS 16.1, *)
  private func updateLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
    guard let state = decodeContentState(arguments) else {
      result(FlutterError(code: "BAD_ARGS", message: "Invalid state payload", details: nil))
      return
    }
    let activities = liveActivities()
    guard !activities.isEmpty else {
      // No updateable activity → tell Flutter to fall through to start.
      result(false)
      return
    }
    let stale = nextPrayerDate(state)
    Task {
      for activity in activities {
        if #available(iOS 16.2, *) {
          await activity.update(
            ActivityContent(state: state, staleDate: stale)
          )
        } else {
          await activity.update(using: state)
        }
      }
      await MainActor.run { result(true) }
    }
  }

  @available(iOS 16.1, *)
  private func endLiveActivity(result: @escaping FlutterResult) {
    let activities = Activity<PrayerActivityAttributes>.activities
    Task {
      for activity in activities {
        await activity.end(dismissalPolicy: .immediate)
      }
      await MainActor.run { result(true) }
    }
  }

  @available(iOS 16.1, *)
  private func decodeContentState(_ arguments: Any?) -> PrayerActivityAttributes.ContentState? {
    guard let dict = arguments as? [String: Any] else { return nil }
    guard
      let activePrayer = dict["activePrayer"] as? String,
      let activePrayerArabic = dict["activePrayerArabic"] as? String,
      let nextPrayer = dict["nextPrayer"] as? String,
      let location = dict["location"] as? String,
      let activeMs = dict["activePrayerEpochMs"] as? NSNumber,
      let nextMs = dict["nextPrayerEpochMs"] as? NSNumber
    else { return nil }

    // Decode the full day schedule (array of {name, epochMs}).
    var schedule: [PrayerActivityAttributes.PrayerStop] = []
    if let rawSchedule = dict["schedule"] as? [[String: Any]] {
      for item in rawSchedule {
        if let name = item["name"] as? String,
           let ms = item["epochMs"] as? NSNumber {
          schedule.append(
            PrayerActivityAttributes.PrayerStop(
              name: name,
              time: Date(timeIntervalSince1970: ms.doubleValue / 1000.0)
            )
          )
        }
      }
    }

    return PrayerActivityAttributes.ContentState(
      activePrayer: activePrayer,
      activePrayerArabic: activePrayerArabic,
      activePrayerTime: Date(timeIntervalSince1970: activeMs.doubleValue / 1000.0),
      nextPrayer: nextPrayer,
      nextPrayerTime: Date(timeIntervalSince1970: nextMs.doubleValue / 1000.0),
      location: location,
      schedule: schedule
    )
  }

  /// The earliest upcoming prayer in the state — used as the activity's
  /// staleDate so iOS re-renders the Live Activity right when a prayer
  /// passes (the view then recomputes "next" from the schedule and the
  /// countdown flips, even while the phone is locked).
  @available(iOS 16.1, *)
  private func nextPrayerDate(
    _ state: PrayerActivityAttributes.ContentState
  ) -> Date {
    let now = Date()
    let future = state.schedule
      .map(\.time)
      .filter { $0 > now }
      .min()
    return future ?? state.nextPrayerTime
  }

  // MARK: - AlarmKit bridge

  /// iOS 26+ system alarms for the prayer-alarm feature. Unlike local
  /// notifications these ring through Silent mode and Focus (the Critical
  /// Alerts entitlement that would do the same for notifications was
  /// refused by App Review). Dart owns the schedule; this side only maps
  /// Dart's integer ids to stable UUIDs and forwards stop-intent launches.
  private func registerAlarmKitChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: AppDelegate.alarmKitChannelName,
      binaryMessenger: messenger
    )
    Self.retainedAlarmKitChannel = channel

    if #available(iOS 26.0, *) {
      NotificationCenter.default.addObserver(
        forName: PrayerAlarmLaunch.notificationName,
        object: nil,
        queue: .main
      ) { note in
        guard let payload = note.userInfo?["payload"] as? String, !payload.isEmpty else { return }
        Self.retainedAlarmKitChannel?.invokeMethod("onLaunch", arguments: payload)
      }
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard #available(iOS 26.0, *) else {
        if call.method == "isSupported" {
          result(false)
        } else {
          result(FlutterError(code: "UNSUPPORTED", message: "AlarmKit requires iOS 26+", details: nil))
        }
        return
      }
      switch call.method {
      case "isSupported":
        result(true)
      case "authorizationState":
        result(Self.alarmAuthString(AlarmManager.shared.authorizationState))
      case "requestAuthorization":
        Task {
          let state = (try? await AlarmManager.shared.requestAuthorization())
            ?? AlarmManager.shared.authorizationState
          await MainActor.run { result(Self.alarmAuthString(state)) }
        }
      case "schedule":
        self?.scheduleAlarms(arguments: call.arguments, result: result)
      case "cancel":
        let ids = (call.arguments as? [NSNumber]) ?? []
        for id in ids {
          let uuid = Self.alarmUUID(id.intValue)
          try? AlarmManager.shared.stop(id: uuid)
          try? AlarmManager.shared.cancel(id: uuid)
          Self.forgetWalkAlarm(uuid)
        }
        result(true)
      case "cancelAll":
        let alarms = (try? AlarmManager.shared.alarms) ?? []
        for alarm in alarms {
          try? AlarmManager.shared.stop(id: alarm.id)
          try? AlarmManager.shared.cancel(id: alarm.id)
        }
        UserDefaults.standard.removeObject(forKey: Self.walkAlarmsKey)
        result(true)
      case "hasActive":
        // A ringing or snoozed (countdown) alarm: Dart skips rescheduling so
        // replacing ids doesn't wipe a snooze the user just started.
        let alarms = (try? AlarmManager.shared.alarms) ?? []
        result(alarms.contains { $0.state != .scheduled })
      case "takePendingLaunch":
        result(Self.takePendingLaunch())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Walk alarms scheduled by `scheduleAlarms`, keyed by UUID string:
  /// {payload, fireMs}. Tapping the alarm's Live Activity / Dynamic Island
  /// opens the app WITHOUT running the stop intent, so the app also looks
  /// here for a walk alarm that is ringing or has just fired.
  private static let walkAlarmsKey = "alarmkit_walk_alarms_v1"
  private static let handledWalkAlarmsKey = "alarmkit_walk_alarms_handled_v1"
  /// How long after firing an unhandled walk alarm still opens the ring screen.
  private static let walkLaunchWindow: TimeInterval = 10 * 60

  @available(iOS 26.0, *)
  private static func takePendingLaunch() -> String? {
    let defaults = UserDefaults.standard
    let walks = defaults.dictionary(forKey: walkAlarmsKey) as? [String: [String: Any]] ?? [:]
    var handled = defaults.dictionary(forKey: handledWalkAlarmsKey) as? [String: Double] ?? [:]
    let nowMs = Date().timeIntervalSince1970 * 1000
    handled = handled.filter { nowMs - $0.value < 2 * walkLaunchWindow * 1000 }
    defer { defaults.set(handled, forKey: handledWalkAlarmsKey) }

    func markHandled(_ key: String) { handled[key] = nowMs }

    // 1) The stop intent ran (Stop button on the alert).
    if let payload = defaults.string(forKey: PrayerAlarmLaunch.pendingPayloadKey), !payload.isEmpty {
      defaults.removeObject(forKey: PrayerAlarmLaunch.pendingPayloadKey)
      for (key, entry) in walks where (entry["payload"] as? String) == payload {
        markHandled(key)
      }
      return payload
    }

    let alarms = (try? AlarmManager.shared.alarms) ?? []
    // 2) A walk alarm is still ringing: the in-app ring screen takes over
    // the sound, so silence the system alert.
    for alarm in alarms where alarm.state == .alerting {
      let key = alarm.id.uuidString
      guard
        let entry = walks[key],
        let payload = entry["payload"] as? String, !payload.isEmpty,
        Self.entry(entry, matches: alarm)
      else { continue }
      try? AlarmManager.shared.stop(id: alarm.id)
      markHandled(key)
      return payload
    }
    // 3) A walk alarm fired a moment ago and was dismissed some other way
    // (e.g. tapping the Dynamic Island).
    let pendingIds = Set(alarms.filter { $0.state == .scheduled }.map { $0.id.uuidString })
    let recent = walks
      .compactMap { key, entry -> (String, String, Double)? in
        guard
          let payload = entry["payload"] as? String, !payload.isEmpty,
          let fireMs = (entry["fireMs"] as? NSNumber)?.doubleValue
        else { return nil }
        return (key, payload, fireMs)
      }
      .filter { (key: String, _: String, fireMs: Double) in
        fireMs <= nowMs && nowMs - fireMs < walkLaunchWindow * 1000
          && handled[key] == nil && !pendingIds.contains(key)
      }
      .max { $0.2 < $1.2 }
    if let recent {
      markHandled(recent.0)
      return recent.1
    }
    return nil
  }

  /// Ids are reused (the test alarm is always 9400), so a walk entry only
  /// counts for the alarm it was recorded with: same fixed fire time.
  @available(iOS 26.0, *)
  private static func entry(_ entry: [String: Any], matches alarm: Alarm) -> Bool {
    guard
      let fireMs = (entry["fireMs"] as? NSNumber)?.doubleValue,
      case .fixed(let date)? = alarm.schedule
    else { return false }
    return abs(date.timeIntervalSince1970 * 1000 - fireMs) < 1000
  }

  private static func forgetWalkAlarm(_ uuid: UUID) {
    let defaults = UserDefaults.standard
    guard var walks = defaults.dictionary(forKey: walkAlarmsKey) else { return }
    walks.removeValue(forKey: uuid.uuidString)
    defaults.set(walks, forKey: walkAlarmsKey)
  }

  /// Dart ids are small positive ints (9100…9999); a fixed UUID prefix keeps
  /// them deterministic so cancel(ids) works across launches.
  private static func alarmUUID(_ id: Int) -> UUID {
    UUID(uuidString: String(format: "00000000-0000-4000-8000-%012X", id))!
  }

  @available(iOS 26.0, *)
  private static func alarmAuthString(_ state: AlarmManager.AuthorizationState) -> String {
    switch state {
    case .authorized: return "authorized"
    case .denied: return "denied"
    case .notDetermined: return "notDetermined"
    @unknown default: return "notDetermined"
    }
  }

  /// Arguments: list of {id, fireEpochMs, kind, title, payload, sound?,
  /// openOnStop, snoozeSeconds, stopLabel, snoozeLabel}. Returns the number
  /// of alarms actually scheduled (AlarmKit caps how many an app may hold;
  /// items are sent soonest-first so the cap drops the farthest ones).
  @available(iOS 26.0, *)
  private func scheduleAlarms(arguments: Any?, result: @escaping FlutterResult) {
    guard let items = arguments as? [[String: Any]] else {
      result(FlutterError(code: "BAD_ARGS", message: "Expected a list of alarms", details: nil))
      return
    }
    Task {
      var scheduled = 0
      var failure: String?
      // Walk alarms that already fired stay in the map until their launch
      // window passes; everything still pending is replaced by this call.
      let nowMs = Date().timeIntervalSince1970 * 1000
      var walks = (UserDefaults.standard.dictionary(forKey: Self.walkAlarmsKey)
        as? [String: [String: Any]] ?? [:])
        .filter { _, entry in
          let fireMs = (entry["fireMs"] as? NSNumber)?.doubleValue ?? 0
          return fireMs <= nowMs && nowMs - fireMs < Self.walkLaunchWindow * 1000
        }
      for item in items {
        guard
          let id = (item["id"] as? NSNumber)?.intValue,
          let fireMs = item["fireEpochMs"] as? NSNumber
        else { continue }
        let fireDate = Date(timeIntervalSince1970: fireMs.doubleValue / 1000.0)
        if fireDate <= Date() { continue }
        let kind = item["kind"] as? String ?? ""
        let title = item["title"] as? String ?? ""
        let payload = item["payload"] as? String ?? ""
        let openOnStop = (item["openOnStop"] as? Bool) ?? false
        let snoozeSeconds = (item["snoozeSeconds"] as? NSNumber)?.doubleValue ?? 0
        let stopLabel = item["stopLabel"] as? String ?? "Stop"
        let snoozeLabel = item["snoozeLabel"] as? String ?? "Snooze"
        let stopIcon = (item["stopIcon"] as? String).flatMap { $0.isEmpty ? nil : $0 }

        let stopButton = AlarmButton(
          text: LocalizedStringResource(stringLiteral: stopLabel),
          textColor: .white,
          systemImageName: stopIcon ?? (openOnStop ? "figure.walk" : "stop.circle")
        )
        let snoozeButton: AlarmButton? = snoozeSeconds > 0
          ? AlarmButton(
              text: LocalizedStringResource(stringLiteral: snoozeLabel),
              textColor: .white,
              systemImageName: "repeat"
            )
          : nil
        let alertTitle = LocalizedStringResource(stringLiteral: title)
        let alert: AlarmPresentation.Alert
        if #available(iOS 26.1, *) {
          alert = AlarmPresentation.Alert(
            title: alertTitle,
            secondaryButton: snoozeButton,
            secondaryButtonBehavior: snoozeButton == nil ? nil : .countdown
          )
        } else {
          alert = AlarmPresentation.Alert(
            title: alertTitle,
            stopButton: stopButton,
            secondaryButton: snoozeButton,
            secondaryButtonBehavior: snoozeButton == nil ? nil : .countdown
          )
        }
        let presentation: AlarmPresentation
        if snoozeButton != nil {
          presentation = AlarmPresentation(
            alert: alert,
            countdown: AlarmPresentation.Countdown(title: alertTitle, pauseButton: nil),
            paused: nil
          )
        } else {
          presentation = AlarmPresentation(alert: alert)
        }
        let attributes = AlarmAttributes<PrayerAlarmMetadata>(
          presentation: presentation,
          metadata: PrayerAlarmMetadata(kind: kind, title: title),
          tintColor: Color(red: 1.0, green: 0.88, blue: 0.62)
        )
        let sound: AlertConfiguration.AlertSound
        if let name = item["sound"] as? String, !name.isEmpty {
          sound = .named(name)
        } else {
          sound = .default
        }
        let configuration = AlarmManager.AlarmConfiguration<PrayerAlarmMetadata>(
          countdownDuration: snoozeButton == nil
            ? nil
            : Alarm.CountdownDuration(preAlert: nil, postAlert: snoozeSeconds),
          schedule: .fixed(fireDate),
          attributes: attributes,
          stopIntent: openOnStop ? OpenPrayerAlarmIntent(payload: payload) : nil,
          secondaryIntent: nil,
          sound: sound
        )
        let uuid = Self.alarmUUID(id)
        try? AlarmManager.shared.cancel(id: uuid)
        // The id may have belonged to an earlier walk alarm; a normal alarm
        // reusing it must not inherit that walk screen.
        walks.removeValue(forKey: uuid.uuidString)
        do {
          _ = try await AlarmManager.shared.schedule(id: uuid, configuration: configuration)
          scheduled += 1
          if openOnStop {
            walks[uuid.uuidString] = ["payload": payload, "fireMs": fireMs]
          }
        } catch AlarmManager.AlarmError.maximumLimitReached {
          failure = "maximumLimitReached"
          break
        } catch {
          failure = error.localizedDescription
        }
      }
      UserDefaults.standard.set(walks, forKey: Self.walkAlarmsKey)
      let count = scheduled
      let err = failure
      await MainActor.run {
        result(["scheduled": count, "error": err as Any])
      }
    }
  }

  // MARK: - Background refresh

  /// Asks iOS for a future background slot to re-push the Live Activity
  /// so its view recomputes from a fresh `Date()`. Without this, the
  /// timeline marker and active-prayer banner freeze at the last render
  /// time while the phone is locked overnight (the big H:MM:SS
  /// countdown keeps ticking on its own — only the schedule-derived
  /// view elements freeze). iOS decides when to actually run the task
  /// based on user habits, battery, and system load; we treat it as
  /// best-effort and rely on the next app open as the fallback.
  @available(iOS 16.1, *)
  private func scheduleLiveActivityRefresh() {
    // No point asking iOS for a refresh slot if no activity is live.
    guard !liveActivities().isEmpty else { return }
    let request = BGAppRefreshTaskRequest(
      identifier: Self.liveActivityRefreshIdentifier
    )
    // Earliest in 30 minutes — iOS treats this as a floor and may
    // delay further. Chaining (we re-submit after each run) approximates
    // periodic refresh through the night.
    request.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      // Background App Refresh disabled by user, duplicate submission,
      // or unsupported device. Nothing to do — the activity will refresh
      // on next foreground.
    }
  }

  @available(iOS 16.1, *)
  private func handleLiveActivityRefresh(task: BGAppRefreshTask) {
    // Reschedule before doing work — iOS allows only one in-flight task
    // per identifier, so resubmitting here keeps the chain going.
    scheduleLiveActivityRefresh()

    task.expirationHandler = {
      task.setTaskCompleted(success: false)
    }

    let activities = liveActivities()
    if activities.isEmpty {
      task.setTaskCompleted(success: true)
      return
    }

    Task {
      for activity in activities {
        let currentState: PrayerActivityAttributes.ContentState
        if #available(iOS 16.2, *) {
          currentState = activity.content.state
        } else {
          currentState = activity.contentState
        }
        // Re-pushing the same content forces iOS to re-render the view
        // body; scheduleActive / scheduleNext / DayTimelineView all call
        // Date() at render time, so the marker, active-prayer banner,
        // and "next prayer" line all advance to the correct values for
        // the current wall clock without needing a server push.
        let stale = nextPrayerDate(currentState)
        if #available(iOS 16.2, *) {
          await activity.update(
            ActivityContent(state: currentState, staleDate: stale)
          )
        } else {
          await activity.update(using: currentState)
        }
      }
      await MainActor.run {
        task.setTaskCompleted(success: true)
      }
    }
  }

  /// Companion to scheduleLiveActivityRefresh. BGProcessingTask gives us
  /// a longer execution window (~1 minute) and is preferentially fired by
  /// iOS when the phone is idle and on a charger — the exact conditions
  /// that produced the overnight freeze before this fix, since most
  /// prayer-app users sleep with the phone charging. Both task types are
  /// chained: whichever iOS happens to fire keeps the Live Activity
  /// fresh, and the next submission queues another window.
  @available(iOS 16.1, *)
  private func scheduleLiveActivityOvernight() {
    guard !liveActivities().isEmpty else { return }
    let request = BGProcessingTaskRequest(
      identifier: Self.liveActivityOvernightIdentifier
    )
    // Earliest in 2 hours — a BGProcessingTask is meant for less frequent,
    // longer work than BGAppRefreshTask. We mostly want one good run
    // during the overnight Isha→Fajr stretch, not constant polling.
    request.earliestBeginDate = Date(timeIntervalSinceNow: 2 * 60 * 60)
    // Don't gate on the charger — many users sleep without plugging in.
    // iOS still strongly prefers to run BGProcessingTask while charging
    // when possible, so leaving this false gets the best of both worlds.
    request.requiresExternalPower = false
    request.requiresNetworkConnectivity = false
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      // Same fall-through as scheduleLiveActivityRefresh: BAR disabled,
      // duplicate submission, or unsupported. The other task type may
      // still fire, and the next foreground re-pushes anyway.
    }
  }

  @available(iOS 16.1, *)
  private func handleLiveActivityOvernight(task: BGProcessingTask) {
    // Same chaining and refresh logic as the BGAppRefreshTask handler.
    scheduleLiveActivityOvernight()

    task.expirationHandler = {
      task.setTaskCompleted(success: false)
    }

    let activities = liveActivities()
    if activities.isEmpty {
      task.setTaskCompleted(success: true)
      return
    }

    Task {
      for activity in activities {
        let currentState: PrayerActivityAttributes.ContentState
        if #available(iOS 16.2, *) {
          currentState = activity.content.state
        } else {
          currentState = activity.contentState
        }
        let stale = nextPrayerDate(currentState)
        if #available(iOS 16.2, *) {
          await activity.update(
            ActivityContent(state: currentState, staleDate: stale)
          )
        } else {
          await activity.update(using: currentState)
        }
      }
      await MainActor.run {
        task.setTaskCompleted(success: true)
      }
    }
  }
}
