package com.custompush.custom_push_native

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class NotificationActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val actionId = intent.getStringExtra("actionId") ?: return
        val notificationData = intent.getStringExtra("notificationData") ?: return

        val data = mapOf(
            "actionId" to actionId,
            "notification" to parseNotificationData(notificationData),
            "timestamp" to System.currentTimeMillis()
        )

        // For now, we store the action data to be retrieved later
        // In a real implementation, you'd want to send this back to Flutter
        // through a method channel if the app is active, or store it for later retrieval

        // Launch the app if it's not running
        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        launchIntent?.let { intent ->
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            intent.putExtra("actionData", data.toString())
            context.startActivity(intent)
        }
    }

    private fun parseNotificationData(data: String): Map<String, Any> {
        return try {
            // Basic parsing - in production you'd want proper JSON parsing
            mapOf("raw" to data)
        } catch (e: Exception) {
            emptyMap()
        }
    }
}