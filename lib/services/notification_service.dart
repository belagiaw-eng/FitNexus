import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal(); 

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true);

    final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin);

    await flutterLocalNotificationsPlugin.initialize(settings: initializationSettings);

    // Request Android exact alarm permissions
    final androidImplementation = flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    androidImplementation?.requestExactAlarmsPermission();
    androidImplementation?.requestNotificationsPermission();
  }

  Future<void> scheduleSessionEndNotification(int id, String sessionName, DateTime endTime) async {
    // Only schedule if the end time is in the future
    if (endTime.isBefore(DateTime.now())) return;

    await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: 'Session Ended',
        body: 'Your $sessionName session has finished. Don\'t forget to renew your session!',
        scheduledDate: tz.TZDateTime.from(endTime, tz.local),
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'session_alerts', 'Session Alerts',
                channelDescription: 'Notifications for when your session ends',
                importance: Importance.max,
                priority: Priority.high,
                ticker: 'ticker')),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  Future<void> showImmediateNotification(int id, String title, String body) async {
    await flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'session_alerts', 'Session Alerts',
          channelDescription: 'Notifications for when your session ends',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }
}
