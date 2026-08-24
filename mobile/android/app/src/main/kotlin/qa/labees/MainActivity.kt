package qa.labees

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // Create the HIGH-importance FCM channel natively at startup so it ALWAYS
    // exists before any push arrives (Stage 2.3). Doing this only in Dart raced
    // with FCM's native display of backgrounded notifications, leaving them on
    // the silent fallback channel. Must match the backend's channelId and the
    // manifest default_notification_channel_id ("labees_orders").
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "labees_orders",
                "Order updates",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Order status and delivery notifications"
                enableVibration(true)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
    }
}
