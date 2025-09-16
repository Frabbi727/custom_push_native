package com.custompush.custom_push_native

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import io.flutter.plugin.common.MethodChannel
import java.net.URL
import kotlinx.coroutines.*

class PushNotificationService : FirebaseMessagingService() {

    private var context: Context? = null
    private var channel: MethodChannel? = null
    private var defaultChannelId: String = "default_channel"
    private var notificationManager: NotificationManager? = null

    fun initialize(context: Context, channel: MethodChannel) {
        this.context = context
        this.channel = channel
        this.notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    }

    fun setDefaultChannelId(channelId: String) {
        this.defaultChannelId = channelId
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)

        val data = mapOf(
            "token" to token,
            "timestamp" to System.currentTimeMillis()
        )
        channel?.invokeMethod("onTokenRefresh", data)
    }

    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        super.onMessageReceived(remoteMessage)

        val notification = createNotificationData(remoteMessage)

        val isAppInForeground = isAppInForeground()

        if (isAppInForeground) {
            channel?.invokeMethod("onNotificationReceived", notification)
        } else {
            showNotification(notification)
        }
    }

    fun showLocalNotification(params: Map<String, Any>) {
        val title = params["title"] as? String ?: ""
        val body = params["body"] as? String ?: ""
        val notificationId = params["notificationId"] as? String ?: System.currentTimeMillis().toString()
        val channelId = params["channelId"] as? String ?: defaultChannelId
        val priority = params["priority"] as? Int ?: NotificationManager.IMPORTANCE_DEFAULT
        val autoCancel = params["autoCancel"] as? Boolean ?: true
        val imageUrl = params["imageUrl"] as? String
        val actions = params["actions"] as? List<Map<String, Any>>

        context?.let { ctx ->
            val intent = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName)
            intent?.let { launchIntent ->
                launchIntent.putExtra("notificationData", params.toString())

                val pendingIntent = PendingIntent.getActivity(
                    ctx,
                    notificationId.hashCode(),
                    launchIntent,
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    } else {
                        PendingIntent.FLAG_UPDATE_CURRENT
                    }
                )

                val notificationBuilder = NotificationCompat.Builder(ctx, channelId)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setSmallIcon(android.R.drawable.ic_dialog_info)
                    .setPriority(convertPriorityToCompat(priority))
                    .setAutoCancel(autoCancel)
                    .setContentIntent(pendingIntent)

                imageUrl?.let { url ->
                    loadImage(url) { bitmap ->
                        bitmap?.let {
                            notificationBuilder.setLargeIcon(it)
                            notificationBuilder.setStyle(NotificationCompat.BigPictureStyle().bigPicture(it))
                        }
                        notificationManager?.notify(notificationId.hashCode(), notificationBuilder.build())
                    }
                } ?: run {
                    notificationManager?.notify(notificationId.hashCode(), notificationBuilder.build())
                }

                actions?.forEach { action ->
                    val actionId = action["id"] as? String ?: ""
                    val actionTitle = action["title"] as? String ?: ""

                    val actionIntent = Intent(ctx, NotificationActionReceiver::class.java)
                    actionIntent.putExtra("actionId", actionId)
                    actionIntent.putExtra("notificationData", params.toString())

                    val actionPendingIntent = PendingIntent.getBroadcast(
                        ctx,
                        "${notificationId}_$actionId".hashCode(),
                        actionIntent,
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        } else {
                            PendingIntent.FLAG_UPDATE_CURRENT
                        }
                    )

                    notificationBuilder.addAction(
                        android.R.drawable.ic_dialog_info,
                        actionTitle,
                        actionPendingIntent
                    )
                }
            }
        }
    }

    private fun createNotificationData(remoteMessage: RemoteMessage): Map<String, Any> {
        return mapOf(
            "title" to (remoteMessage.notification?.title ?: ""),
            "body" to (remoteMessage.notification?.body ?: ""),
            "data" to remoteMessage.data,
            "notificationId" to (remoteMessage.messageId ?: System.currentTimeMillis().toString()),
            "imageUrl" to (remoteMessage.notification?.imageUrl?.toString() ?: ""),
            "sound" to (remoteMessage.notification?.sound ?: ""),
            "priority" to 0,
            "autoCancel" to true,
            "appState" to if (isAppInForeground()) "foreground" else "background",
            "receivedAt" to System.currentTimeMillis()
        )
    }

    private fun showNotification(notificationData: Map<String, Any>) {
        context?.let { ctx ->
            val title = notificationData["title"] as? String ?: ""
            val body = notificationData["body"] as? String ?: ""
            val notificationId = notificationData["notificationId"] as? String ?: System.currentTimeMillis().toString()
            val imageUrl = notificationData["imageUrl"] as? String

            val intent = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName)
            intent?.let { launchIntent ->
                launchIntent.putExtra("notificationData", notificationData.toString())

                val pendingIntent = PendingIntent.getActivity(
                    ctx,
                    notificationId.hashCode(),
                    launchIntent,
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    } else {
                        PendingIntent.FLAG_UPDATE_CURRENT
                    }
                )

                val notificationBuilder = NotificationCompat.Builder(ctx, defaultChannelId)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setSmallIcon(android.R.drawable.ic_dialog_info)
                    .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                    .setAutoCancel(true)
                    .setContentIntent(pendingIntent)

                imageUrl?.let { url ->
                    if (url.isNotEmpty()) {
                        loadImage(url) { bitmap ->
                            bitmap?.let {
                                notificationBuilder.setLargeIcon(it)
                                notificationBuilder.setStyle(NotificationCompat.BigPictureStyle().bigPicture(it))
                            }
                            notificationManager?.notify(notificationId.hashCode(), notificationBuilder.build())
                        }
                    } else {
                        notificationManager?.notify(notificationId.hashCode(), notificationBuilder.build())
                    }
                } ?: run {
                    notificationManager?.notify(notificationId.hashCode(), notificationBuilder.build())
                }
            }
        }
    }

    private fun loadImage(imageUrl: String, callback: (Bitmap?) -> Unit) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val url = URL(imageUrl)
                val bitmap = BitmapFactory.decodeStream(url.openConnection().getInputStream())
                withContext(Dispatchers.Main) {
                    callback(bitmap)
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    callback(null)
                }
            }
        }
    }

    private fun convertPriorityToCompat(priority: Int): Int {
        return when (priority) {
            -2 -> NotificationCompat.PRIORITY_MIN
            -1 -> NotificationCompat.PRIORITY_LOW
            0 -> NotificationCompat.PRIORITY_DEFAULT
            1 -> NotificationCompat.PRIORITY_HIGH
            2 -> NotificationCompat.PRIORITY_MAX
            else -> NotificationCompat.PRIORITY_DEFAULT
        }
    }

    private fun isAppInForeground(): Boolean {
        return try {
            androidx.lifecycle.ProcessLifecycleOwner.get().lifecycle.currentState.isAtLeast(
                androidx.lifecycle.Lifecycle.State.STARTED
            )
        } catch (e: Exception) {
            false
        }
    }
}