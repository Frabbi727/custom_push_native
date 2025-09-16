package com.custompush.custom_push_native

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationManagerCompat
import androidx.lifecycle.ProcessLifecycleOwner
import androidx.lifecycle.LifecycleObserver
import androidx.lifecycle.OnLifecycleEvent
import androidx.lifecycle.Lifecycle
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.atomic.AtomicInteger

class CustomPushNativePlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware,
    LifecycleObserver {

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null
    private val badgeCount = AtomicInteger(0)
    private var notificationManager: NotificationManager? = null
    private val pushNotificationService = PushNotificationService()

    companion object {
        const val CHANNEL_NAME = "custom_push_native"
        const val DEFAULT_CHANNEL_ID = "default_channel"
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        notificationManager = context?.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        ProcessLifecycleOwner.get().lifecycle.addObserver(this)

        pushNotificationService.initialize(context!!, channel)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${Build.VERSION.RELEASE}")
            }
            "initialize" -> {
                handleInitialize(call, result)
            }
            "getToken" -> {
                handleGetToken(result)
            }
            "requestPermissions" -> {
                handleRequestPermissions(result)
            }
            "areNotificationsEnabled" -> {
                handleAreNotificationsEnabled(result)
            }
            "setBadgeCount" -> {
                handleSetBadgeCount(call, result)
            }
            "getBadgeCount" -> {
                handleGetBadgeCount(result)
            }
            "clearAllNotifications" -> {
                handleClearAllNotifications(result)
            }
            "cancelNotification" -> {
                handleCancelNotification(call, result)
            }
            "showLocalNotification" -> {
                handleShowLocalNotification(call, result)
            }
            "getCurrentAppState" -> {
                handleGetCurrentAppState(result)
            }
            "createNotificationChannel" -> {
                handleCreateNotificationChannel(call, result)
            }
            "deleteNotificationChannel" -> {
                handleDeleteNotificationChannel(call, result)
            }
            "subscribeToTopic" -> {
                handleSubscribeToTopic(call, result)
            }
            "unsubscribeFromTopic" -> {
                handleUnsubscribeFromTopic(call, result)
            }
            "setAutoInitEnabled" -> {
                handleSetAutoInitEnabled(call, result)
            }
            "deleteToken" -> {
                handleDeleteToken(result)
            }
            "getDeliveredNotifications" -> {
                handleGetDeliveredNotifications(result)
            }
            "removeDeliveredNotification" -> {
                handleRemoveDeliveredNotification(call, result)
            }
            "removeAllDeliveredNotifications" -> {
                handleRemoveAllDeliveredNotifications(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun handleInitialize(call: MethodCall, result: Result) {
        try {
            val arguments = call.arguments as? Map<String, Any> ?: emptyMap()
            val channelId = arguments["androidChannelId"] as? String ?: DEFAULT_CHANNEL_ID
            val channelName = arguments["androidChannelName"] as? String ?: "Default Notifications"
            val channelDescription = arguments["androidChannelDescription"] as? String ?: "Default notification channel"
            val priority = arguments["defaultPriority"] as? Int ?: NotificationManager.IMPORTANCE_DEFAULT

            createDefaultNotificationChannel(channelId, channelName, channelDescription, priority)
            pushNotificationService.setDefaultChannelId(channelId)

            result.success(null)
        } catch (e: Exception) {
            result.error("INIT_ERROR", "Failed to initialize: ${e.message}", null)
        }
    }

    private fun handleGetToken(result: Result) {
        FirebaseMessaging.getInstance().token
            .addOnCompleteListener { task ->
                if (!task.isSuccessful) {
                    result.error("TOKEN_ERROR", "Failed to get token: ${task.exception?.message}", null)
                    return@addOnCompleteListener
                }
                result.success(task.result)
            }
    }

    private fun handleRequestPermissions(result: Result) {
        activity?.let { currentActivity ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                currentActivity.requestPermissions(
                    arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                    1001
                )
            }
        }
        result.success(null)
    }

    private fun handleAreNotificationsEnabled(result: Result) {
        context?.let { ctx ->
            val enabled = NotificationManagerCompat.from(ctx).areNotificationsEnabled()
            result.success(enabled)
        } ?: result.success(false)
    }

    private fun handleSetBadgeCount(call: MethodCall, result: Result) {
        val count = call.argument<Int>("count") ?: 0
        badgeCount.set(count)
        result.success(null)
    }

    private fun handleGetBadgeCount(result: Result) {
        result.success(badgeCount.get())
    }

    private fun handleClearAllNotifications(result: Result) {
        notificationManager?.cancelAll()
        result.success(null)
    }

    private fun handleCancelNotification(call: MethodCall, result: Result) {
        val notificationId = call.argument<String>("notificationId")
        notificationId?.let { id ->
            notificationManager?.cancel(id.hashCode())
        }
        result.success(null)
    }

    private fun handleShowLocalNotification(call: MethodCall, result: Result) {
        try {
            val arguments = call.arguments as? Map<String, Any> ?: emptyMap()
            pushNotificationService.showLocalNotification(arguments)
            result.success(null)
        } catch (e: Exception) {
            result.error("NOTIFICATION_ERROR", "Failed to show notification: ${e.message}", null)
        }
    }

    private fun handleGetCurrentAppState(result: Result) {
        val isInForeground = ProcessLifecycleOwner.get().lifecycle.currentState.isAtLeast(Lifecycle.State.STARTED)
        val state = if (isInForeground) "foreground" else "background"
        result.success(state)
    }

    private fun handleCreateNotificationChannel(call: MethodCall, result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val arguments = call.arguments as? Map<String, Any> ?: emptyMap()
            val channelId = arguments["channelId"] as? String ?: DEFAULT_CHANNEL_ID
            val channelName = arguments["channelName"] as? String ?: "Default"
            val channelDescription = arguments["channelDescription"] as? String
            val priority = arguments["priority"] as? Int ?: NotificationManager.IMPORTANCE_DEFAULT

            createNotificationChannel(channelId, channelName, channelDescription, priority)
        }
        result.success(null)
    }

    private fun handleDeleteNotificationChannel(call: MethodCall, result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channelId = call.argument<String>("channelId")
            channelId?.let { id ->
                notificationManager?.deleteNotificationChannel(id)
            }
        }
        result.success(null)
    }

    private fun handleSubscribeToTopic(call: MethodCall, result: Result) {
        val topic = call.argument<String>("topic")
        topic?.let { topicName ->
            FirebaseMessaging.getInstance().subscribeToTopic(topicName)
                .addOnCompleteListener { task ->
                    if (task.isSuccessful) {
                        result.success(null)
                    } else {
                        result.error("TOPIC_ERROR", "Failed to subscribe: ${task.exception?.message}", null)
                    }
                }
        } ?: result.error("INVALID_TOPIC", "Topic name is required", null)
    }

    private fun handleUnsubscribeFromTopic(call: MethodCall, result: Result) {
        val topic = call.argument<String>("topic")
        topic?.let { topicName ->
            FirebaseMessaging.getInstance().unsubscribeFromTopic(topicName)
                .addOnCompleteListener { task ->
                    if (task.isSuccessful) {
                        result.success(null)
                    } else {
                        result.error("TOPIC_ERROR", "Failed to unsubscribe: ${task.exception?.message}", null)
                    }
                }
        } ?: result.error("INVALID_TOPIC", "Topic name is required", null)
    }

    private fun handleSetAutoInitEnabled(call: MethodCall, result: Result) {
        val enabled = call.argument<Boolean>("enabled") ?: true
        FirebaseMessaging.getInstance().isAutoInitEnabled = enabled
        result.success(null)
    }

    private fun handleDeleteToken(result: Result) {
        FirebaseMessaging.getInstance().deleteToken()
            .addOnCompleteListener { task ->
                if (task.isSuccessful) {
                    result.success(null)
                } else {
                    result.error("TOKEN_ERROR", "Failed to delete token: ${task.exception?.message}", null)
                }
            }
    }

    private fun handleGetDeliveredNotifications(result: Result) {
        result.success(emptyMap<String, Any>())
    }

    private fun handleRemoveDeliveredNotification(call: MethodCall, result: Result) {
        val notificationId = call.argument<String>("notificationId")
        notificationId?.let { id ->
            notificationManager?.cancel(id.hashCode())
        }
        result.success(null)
    }

    private fun handleRemoveAllDeliveredNotifications(result: Result) {
        notificationManager?.cancelAll()
        result.success(null)
    }

    private fun createDefaultNotificationChannel(channelId: String, channelName: String, channelDescription: String, importance: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel(channelId, channelName, channelDescription, importance)
        }
    }

    private fun createNotificationChannel(channelId: String, channelName: String, channelDescription: String?, importance: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(channelId, channelName, importance)
            channelDescription?.let { channel.description = it }
            notificationManager?.createNotificationChannel(channel)
        }
    }

    @OnLifecycleEvent(Lifecycle.Event.ON_START)
    fun onMoveToForeground() {
        val data = mapOf(
            "state" to "foreground",
            "timestamp" to System.currentTimeMillis()
        )
        channel.invokeMethod("onAppLifecycleChanged", data)
    }

    @OnLifecycleEvent(Lifecycle.Event.ON_STOP)
    fun onMoveToBackground() {
        val data = mapOf(
            "state" to "background",
            "timestamp" to System.currentTimeMillis()
        )
        channel.invokeMethod("onAppLifecycleChanged", data)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        ProcessLifecycleOwner.get().lifecycle.removeObserver(this)
        context = null
    }
}