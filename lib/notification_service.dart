import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

class NotificationService {
  // Initialize notification settings
  static Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher'); 
    final initSettings = InitializationSettings(android: androidInit);
    await _fln.initialize(initSettings);
  }

  // Show notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'default_channel_id', // Channel ID
      'Default',             // Channel name
      channelDescription: 'General notifications', // Channel description
      importance: Importance.max,
      priority: Priority.high,

    );

    const platformDetails = NotificationDetails(android: androidDetails);
    await _fln.show(id, title, body, platformDetails);
  }
}
