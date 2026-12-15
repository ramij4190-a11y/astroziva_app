package com.astroziva.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

class NotificationPollJobService : JobService() {

    companion object {
        private const val JOB_ID = 9042
        private const val PREFS = "az_notif_prefs"
        private const val KEY_LAST_ID = "last_notif_id"
        private const val CHANNEL_ID = "astroziva_alerts"

        fun schedule(context: Context) {
            val scheduler = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as? JobScheduler ?: return
            val comp = ComponentName(context, NotificationPollJobService::class.java)
            val builder = JobInfo.Builder(JOB_ID, comp)
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPersisted(false)
                .setPeriodic(15 * 60 * 1000L)
            scheduler.schedule(builder.build())
        }

        fun showSystemNotification(context: Context, id: Int, title: String, body: String) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "AstroZiva Updates & Alerts",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Puja updates, astrology alerts, and special offers"
                    enableVibration(true)
                }
                manager.createNotificationChannel(channel)
            }

            val tapIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(context, id, tapIntent, pendingFlags)

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context).setPriority(Notification.PRIORITY_HIGH)
            }

            val notification = builder
                .setSmallIcon(R.drawable.ic_stat_astroziva)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setDefaults(Notification.DEFAULT_ALL)
                .setAutoCancel(true)
                .setContentIntent(pendingIntent)
                .build()

            manager.notify(id, notification)
        }
    }

    override fun onStartJob(params: JobParameters?): Boolean {
        Thread {
            try {
                val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                val lastId = prefs.getInt(KEY_LAST_ID, 0)
                val url = URL("https://www.astroziva.com/api/mobile_app.php?action=notifications&after_id=$lastId")
                val conn = (url.openConnection() as HttpURLConnection).apply {
                    requestMethod = "GET"
                    connectTimeout = 8000
                    readTimeout = 8000
                }
                if (conn.responseCode == 200) {
                    val text = conn.inputStream.bufferedReader().use { it.readText() }
                    val json = JSONObject(text)
                    if (json.optBoolean("success", false)) {
                        val arr = json.optJSONArray("notifications")
                        if (arr != null && arr.length() > 0) {
                            var maxId = lastId
                            for (i in arr.length() - 1 downTo 0) {
                                val item = arr.optJSONObject(i) ?: continue
                                val id = item.optInt("id", 0)
                                if (id > lastId) {
                                    showSystemNotification(
                                        applicationContext,
                                        id,
                                        item.optString("title", "AstroZiva"),
                                        item.optString("body", "")
                                    )
                                    if (id > maxId) maxId = id
                                }
                            }
                            if (maxId > lastId) {
                                prefs.edit().putInt(KEY_LAST_ID, maxId).apply()
                            }
                        }
                    }
                }
                conn.disconnect()
            } catch (_: Exception) {
            } finally {
                jobFinished(params, false)
            }
        }.start()
        return true
    }

    override fun onStopJob(params: JobParameters?): Boolean = false
}
