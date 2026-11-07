package com.osmyildiz.digitalminaret

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat

// Android equivalent of the iOS Live Activity: a persistent "ongoing"
// notification with a custom RemoteViews layout that mirrors the lock-screen
// prayer card.
//
// CRITICAL: this is rendered ENTIRELY from WidgetData.load(prefs), exactly like
// the home-screen widgets. We do NOT trust pre-baked text pushed from Flutter
// — that approach (frozen strings refreshed only by a 24h WorkManager) caused
// the "stuck", "yesterday's timeline in the morning" and "Fajr shows 0:00"
// bugs. WidgetData rebases stale epochs onto today and recomputes the active
// prayer / remaining / progress live from the clock on every render.
//
// Because a notification can't tick itself, we re-render once a minute via an
// AlarmManager broadcast to [TimelineTickReceiver] (best-effort; batched in
// Doze) and re-arm on boot.
object PrayerOngoingNotification {

    const val NOTIFICATION_ID = 9_000_001
    const val TICK_ACTION = "com.osmyildiz.digitalminaret.TIMELINE_TICK"
    const val DISMISS_ACTION = "com.osmyildiz.digitalminaret.TIMELINE_DISMISSED"
    private const val CHANNEL_ID = "prayer_ongoing_channel"
    private const val CHANNEL_NAME = "Active Prayer Status"
    private const val HOME_WIDGET_PREFS = "HomeWidgetPreferences"
    private const val STATE_PREFS = "prayer_ongoing_state"
    private const val KEY_ACTIVE = "active"
    private const val TICK_REQUEST = 9_000_002
    private const val DISMISS_REQUEST = 9_000_003
    private const val TICK_INTERVAL_MS = 60_000L

    /// Render the notification from the current widget data. Self-healing
    /// across day boundaries; ignores any stale Flutter-pushed text.
    fun showFromPrefs(context: Context) {
        val prefs = context.getSharedPreferences(
            HOME_WIDGET_PREFS, Context.MODE_PRIVATE,
        )
        val state = WidgetData.load(prefs)
        // Don't show a fabricated card when there's no real schedule yet.
        if (state.prayers.isEmpty()) {
            cancel(context)
            return
        }

        ensureChannel(context)
        markActive(context, true)

        val location = state.location
        val activePrayer = state.activeName
        val activeArabic = WidgetData.arabicNameFor(state.activeKey)
        val activeTime = WidgetData.formatTime(state.activeTime)
        val nextPrayer = state.nextName
        val nextTime = WidgetData.formatTime(state.nextTime)
        val remaining = state.remaining
        val progress = state.progress
        val epochs = state.prayers.map { it.time.time }

        val collapsed = RemoteViews(
            context.packageName, R.layout.notification_ongoing_collapsed,
        ).apply {
            setTextViewText(R.id.notif_active_prayer, activePrayer.uppercase())
            setTextViewText(R.id.notif_active_time, activeTime)
            setTextViewText(R.id.notif_remaining, remaining)
            setTextViewText(R.id.notif_next_prayer, "→ $nextPrayer $nextTime")
            setProgressBar(R.id.notif_progress, 100, progress, false)
            setTextColor(R.id.notif_remaining, colorForRemaining(remaining))
        }

        val timelineBitmap = TimelineBitmapRenderer.render(
            context = context,
            widthDp = 320,
            heightDp = 26,
            prayerEpochs = epochs,
            nowMs = System.currentTimeMillis(),
        )

        val expanded = RemoteViews(
            context.packageName, R.layout.notification_ongoing_expanded,
        ).apply {
            setTextViewText(R.id.notif_location, location)
            setImageViewBitmap(R.id.notif_arc, timelineBitmap)
            setTextViewText(R.id.notif_active_arabic, activeArabic)
            setTextViewText(R.id.notif_active_prayer, activePrayer.uppercase())
            setTextViewText(R.id.notif_active_time, activeTime)
            setTextViewText(R.id.notif_remaining, remaining)
            setTextViewText(R.id.notif_next_label, nextPrayer.uppercase())
            setTextViewText(R.id.notif_next_time, nextTime)
            setProgressBar(R.id.notif_progress, 100, progress, false)
            setTextColor(R.id.notif_remaining, colorForRemaining(remaining))
        }

        val launchIntent = Intent(context, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setContentIntent(pendingIntent)
            .setDeleteIntent(dismissIntent(context))
            .setShowWhen(false)

        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, builder.build())

        scheduleNextTick(context)
    }

    fun cancel(context: Context) {
        markActive(context, false)
        cancelTick(context)
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(NOTIFICATION_ID)
    }

    fun isActive(context: Context): Boolean =
        context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_ACTIVE, false)

    /// Called when the user swipes the notification away (via the delete
    /// intent below). Without this, [isActive] stayed true forever after a
    /// user dismissal, so the next TICK_ACTION alarm re-rendered and reposted
    /// the notification a minute later — the "I deleted it but it came back"
    /// bug. A fresh Flutter "start"/"update" call (next prayer recompute)
    /// is what legitimately brings it back.
    fun onDismissed(context: Context) {
        markActive(context, false)
        cancelTick(context)
    }

    private fun markActive(context: Context, active: Boolean) {
        context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE)
            .edit().putBoolean(KEY_ACTIVE, active).apply()
    }

    /// Schedule the next ~1-minute re-render. Uses setAndAllowWhileIdle so it
    /// needs no exact-alarm permission; the OS may batch it in Doze, which is
    /// fine for a status surface.
    fun scheduleNextTick(context: Context) {
        val alarm =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val triggerAt = System.currentTimeMillis() + TICK_INTERVAL_MS
        try {
            alarm.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, triggerAt, tickIntent(context),
            )
        } catch (_: Throwable) {
            alarm.set(AlarmManager.RTC_WAKEUP, triggerAt, tickIntent(context))
        }
    }

    private fun cancelTick(context: Context) {
        val alarm =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarm.cancel(tickIntent(context))
    }

    private fun tickIntent(context: Context): PendingIntent {
        val intent = Intent(context, TimelineTickReceiver::class.java).apply {
            action = TICK_ACTION
        }
        return PendingIntent.getBroadcast(
            context,
            TICK_REQUEST,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun dismissIntent(context: Context): PendingIntent {
        val intent = Intent(context, TimelineTickReceiver::class.java).apply {
            action = DISMISS_ACTION
        }
        return PendingIntent.getBroadcast(
            context,
            DISMISS_REQUEST,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return

        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Live prayer status that stays in the notification shade."
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    /// Urgency color from the live remaining-ms (re-parsed from WidgetData's
    /// formatted string: "HHh MMm" or "MMm").
    private fun colorForRemaining(remaining: String): Int {
        val urgentMs = 5 * 60 * 1000
        val warnMs = 15 * 60 * 1000
        val regex = Regex("(?:(\\d+)h\\s*)?(\\d+)m")
        val match = regex.find(remaining) ?: return Color.parseColor("#FFE6A8")
        val h = match.groupValues[1].toIntOrNull() ?: 0
        val m = match.groupValues[2].toIntOrNull() ?: 0
        val ms = (h * 3_600_000) + (m * 60_000)
        return when {
            ms < urgentMs -> Color.parseColor("#E85A5A")
            ms < warnMs -> Color.parseColor("#FFA552")
            else -> Color.parseColor("#FFE6A8")
        }
    }
}
