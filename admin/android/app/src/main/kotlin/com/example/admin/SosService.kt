package com.example.admin

import android.app.*
import android.content.Intent
import android.graphics.PixelFormat
import android.media.AudioManager
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.*
import android.provider.Settings
import android.util.Log
import android.view.LayoutInflater
import android.view.WindowManager
import android.widget.ImageView
import io.socket.client.IO
import io.socket.client.Socket

class SosService : Service() {

    private lateinit var socket: Socket
    private lateinit var windowManager: WindowManager
    private var sosView: android.view.View? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    // 🔊 Alarm sound
    private var ringtone: Ringtone? = null
    private lateinit var audioManager: AudioManager

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createNotificationChannel()

        startForeground(
            1,
            Notification.Builder(this, "SOS_CHANNEL")
                .setContentTitle("SOS Alert Active")
                .setSmallIcon(android.R.drawable.ic_dialog_alert)
                .build()
        )

        val url = intent?.getStringExtra("SERVER_URL") ?: return START_STICKY
        connectSocket(url)

        return START_STICKY
    }

    // 🔌 SOCKET CONNECTION
    private fun connectSocket(url: String) {
        try {
            socket = IO.socket(url)
        } catch (e: Exception) {
            Log.e("SOS_SERVICE", "Socket init failed", e)
            return
        }

        socket.on("ADMIN_SOS_ALERT") {
            mainHandler.post {
                showOverlay()
                startAlarm()
            }
        }

        socket.connect()
    }

    // 🟥 SHOW OVERLAY
    private fun showOverlay() {
        if (!Settings.canDrawOverlays(this)) return
        if (sosView != null) return

        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        sosView = LayoutInflater.from(this).inflate(R.layout.sos_popup, null)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )

        sosView!!.findViewById<ImageView>(R.id.btnClose).setOnClickListener {
            stopAlarm()
            removeOverlay()
        }

        windowManager.addView(sosView, params)
    }

    // 🔊 START ALARM (IGNORES SILENT & LOW VOLUME)
    private fun startAlarm() {
        if (ringtone != null) return

        audioManager = getSystemService(AUDIO_SERVICE) as AudioManager

        // 🔊 FORCE ALARM VOLUME TO MAX
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_ALARM)
        audioManager.setStreamVolume(
            AudioManager.STREAM_ALARM,
            maxVolume,
            0
        )

        val alarmUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        ringtone = RingtoneManager.getRingtone(this, alarmUri)
        ringtone?.audioAttributes = android.media.AudioAttributes.Builder()
            .setUsage(android.media.AudioAttributes.USAGE_ALARM)
            .build()

        ringtone?.play()
    }

    // 🔕 STOP ALARM
    private fun stopAlarm() {
        ringtone?.stop()
        ringtone = null
    }

    private fun removeOverlay() {
        sosView?.let {
            windowManager.removeView(it)
            sosView = null
        }
    }

    override fun onDestroy() {
        stopAlarm()
        socket.disconnect()
        socket.off()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    // 🔔 NOTIFICATION CHANNEL
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "SOS_CHANNEL",
                "SOS Alerts",
                NotificationManager.IMPORTANCE_HIGH
            )
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }
}
