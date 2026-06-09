import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../db_model/food_item.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  @visibleForTesting
  NotificationService.internal(this._notificationsPlugin);

  NotificationService._internal() : _notificationsPlugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _notificationsPlugin;

  Future<void> init() async {
    tz_data.initializeTimeZones();
    
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timezoneInfo.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Warsaw'));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
      debugPrint("Ustawiono strefę zastępczą z powodu błędu: $e");
    }
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        debugPrint("Kliknięto powiadomienie: ${details.id}");
      },
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleNotification(FoodItem food, int daysBefore, TimeOfDay notificationTime) async {
    if (food.id == null) return;
    
    final notificationDate = food.expirationDate.subtract(Duration(days: daysBefore));

    final scheduledDate = DateTime(
      notificationDate.year,
      notificationDate.month,
      notificationDate.day,
      notificationTime.hour,
      notificationTime.minute,
      0
    );
    print("zaplanowano ${food.name} - $scheduledDate");

    final now = DateTime.now();
    
    if (scheduledDate.isBefore(now)) return;

    await _notificationsPlugin.zonedSchedule(
      food.id!,
      'Zbliża się termin ważności: ${food.name[0].toUpperCase() + food.name.substring(1)}',
      'Termin ważności "${food.name[0].toUpperCase() + food.name.substring(1)}" minie za $daysBefore dni (${food.formattedExpirationDate}).',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'expiration_alerts',
          'Powiadomienia o terminach',
          channelDescription: 'Przypomnienia o kończącej się dacie ważności produktów',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}
