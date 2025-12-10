import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_service.dart';  // Import the local notification service

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize Local Notifications Plugin
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('ic_launcher'); // Correct icon name
    final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request permissions for iOS
    NotificationSettings settings = await _firebaseMessaging.requestPermission();
    print("User granted permission: ${settings.authorizationStatus}");

    // Get FCM Token
    String? token = await _firebaseMessaging.getToken();
    print("FCM Token: $token");

    // Initialize NotificationService
    await NotificationService.init();  // Initialize local notifications

    // Listen for foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print("Foreground Message: ${message.notification?.title}, ${message.notification?.body}");
      // Show Local Notification using NotificationService
      await NotificationService.showNotification(
        id: 0, // You can customize the ID as needed
        title: message.notification?.title ?? 'No Title',
        body: message.notification?.body ?? 'No Body',
      );
    });
  
    // Handle background notifications (for both background and terminated states)
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print("Background Message: ${message.notification?.title}, ${message.notification?.body}");
    // Show local notification in the background handler
    await NotificationService.showNotification(
      id: 0, // You can customize the ID as needed
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? 'No Body',
    );
  }
}
