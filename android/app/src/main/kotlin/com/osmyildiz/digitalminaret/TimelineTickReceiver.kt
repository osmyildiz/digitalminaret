package com.osmyildiz.digitalminaret

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

// Drives the lock-screen prayer-timeline notification's ~1-minute re-render
// (PrayerOngoingNotification can't tick itself) and re-arms it after a reboot.
// The periodic TICK_ACTION alarm and BOOT_COMPLETED land here and re-render
// from live WidgetData if the timeline is currently active; DISMISS_ACTION
// (the notification's delete intent) lands here when the user swipes the
// notification away, so we stop treating it as active instead of letting the
// next tick resurrect it.
class TimelineTickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action == PrayerOngoingNotification.DISMISS_ACTION) {
            PrayerOngoingNotification.onDismissed(context)
            return
        }
        if (!PrayerOngoingNotification.isActive(context)) return
        // showFromPrefs both re-renders and schedules the next tick.
        PrayerOngoingNotification.showFromPrefs(context)
    }
}
