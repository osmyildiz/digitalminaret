# Prayer Alarm — Platform Risk Register (SPEC §12)

Verified against Flutter 3.41 / Dart `^3.8.1`, early 2026. Confirm before shipping.

## Package verdicts

| Package | Version | Verdict | Note |
|---|---|---|---|
| `pedometer` | 4.2.0 | **USE** | Background step count while locked, but OS-throttled & hardware-dependent. Android needs `ACTIVITY_RECOGNITION`; iOS needs `NSMotionUsageDescription`. Backs `GaitSource`. |
| `sensors_plus` | 7.0.0 | **FOREGROUND ONLY** | Raw accel suspended when backgrounded/locked. Use only for in-app, screen-on gait confirmation fallback. |
| `android_alarm_manager_plus` | 5.0.0 | **USE (caveat)** | Must request `SCHEDULE_EXACT_ALARM` ourselves on Android 14 (denied by default). Only needed if we must run Dart in a bg isolate at fire time — otherwise `flutter_local_notifications` exact mode may suffice. |
| `flutter_local_notifications` (FSI) | 22.0.1 | **USE** | Full-screen intent solid. **We are pinned at ^17 — plan upgrade** for A14/A15 permission helpers (`canUseFullScreenIntent()`, `requestFullScreenIntentPermission()`). |
| `flutter_local_notifications` (iOS critical) | 22.0.1 | **RISKY** | API exists but inert without Apple-granted special entitlement. |

## iOS critical alerts — checklist
- [ ] Apple special-entitlement request `com.apple.developer.usernotifications.critical-alerts` (weeks–months; not guaranteed for an alarm app).
- [ ] After grant: add to `*.entitlements`, regenerate provisioning profile, re-sign.
- [ ] `DarwinInitializationSettings(requestCriticalPermission: true)` + per-alert `presentCriticalAlert: true`.
- [ ] **Ship a non-critical fallback** (loud custom sound + repeated notifications) — approval may be denied.

## Android full-screen-intent + exact-alarm — checklist
- [ ] Manifest: `USE_FULL_SCREEN_INTENT`, `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK`, `FOREGROUND_SERVICE`.
- [ ] Launch activity: `android:showWhenLocked="true"`, `android:turnScreenOn="true"`.
- [ ] Runtime: `canUseFullScreenIntent()` + `requestFullScreenIntentPermission()`; route to `SCHEDULE_EXACT_ALARM` on A14 via `permission_handler`.
- [ ] **Play Console full-screen-intent declaration** (alarm core-function) — or it's revoked at install. Biggest compliance item.
- [ ] Request `ignoreBatteryOptimizations` + in-app OEM auto-start/whitelist guidance (Xiaomi/Huawei/Samsung kill bg processes; no programmatic full fix).

## Design consequences already baked into the module
- `GaitSource` is an abstraction (see `application/gait_verifier.dart`) so the core compiles/tests without any sensor plugin and we can swap pedometer ↔ accelerometer fallback.
- `NightWindow` clamps/guards handle short summer nights & high-latitude collapse (SPEC §10) purely, no platform dependency.
- No new package is added to `pubspec.yaml` yet — the platform-dependent data layer (sensor + alarm scheduling) is deferred until the above checklists are actioned, keeping `flutter analyze` at 0 and avoiding an unvetted dependency bump.
