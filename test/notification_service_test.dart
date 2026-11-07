import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/common/notification_service.dart';
import 'package:foodsaver/database/food_item.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MockFlutterLocalNotificationsPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

class MockAndroidFlutterLocalNotificationsPlugin extends Mock implements AndroidFlutterLocalNotificationsPlugin {}

void main() {
  late NotificationService notificationService;
  late MockFlutterLocalNotificationsPlugin mockNotificationsPlugin;
  late MockAndroidFlutterLocalNotificationsPlugin mockAndroidPlugin;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
    
    registerFallbackValue(const InitializationSettings(
      android: AndroidInitializationSettings('app_icon'),
      iOS: DarwinInitializationSettings(),
    ));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(tz.TZDateTime.from(DateTime.now(), tz.local));
    registerFallbackValue(AndroidScheduleMode.exactAllowWhileIdle);
    registerFallbackValue(UILocalNotificationDateInterpretation.absoluteTime);
  });

  setUp(() {
    mockNotificationsPlugin = MockFlutterLocalNotificationsPlugin();
    mockAndroidPlugin = MockAndroidFlutterLocalNotificationsPlugin();
    notificationService = NotificationService.internal(mockNotificationsPlugin);

    when(() => mockNotificationsPlugin.initialize(
          any(),
          onDidReceiveNotificationResponse: any(named: 'onDidReceiveNotificationResponse'),
        )).thenAnswer((_) async => true);

    when(() => mockNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>())
        .thenReturn(mockAndroidPlugin);
        
    when(() => mockAndroidPlugin.requestNotificationsPermission()).thenAnswer((_) async => true);
  });

  group('NotificationService', () {
    test('init initializes the plugin and requests permissions', () async {
      await notificationService.init();

      verify(() => mockNotificationsPlugin.initialize(
            any(),
            onDidReceiveNotificationResponse: any(named: 'onDidReceiveNotificationResponse'),
          )).called(1);
      verify(() => mockAndroidPlugin.requestNotificationsPermission()).called(1);
    });

    test('scheduleNotification schedules a notification for future date', () async {
      final food = FoodItem(
        id: 1,
        name: 'Milk',
        dateAdded: DateTime.now(),
        expirationDate: DateTime.now().add(const Duration(days: 5)),
      );

      when(() => mockNotificationsPlugin.zonedSchedule(
            any(),
            any(),
            any(),
            any(),
            any(),
            androidScheduleMode: any(named: 'androidScheduleMode'),
            uiLocalNotificationDateInterpretation: any(named: 'uiLocalNotificationDateInterpretation'),
          )).thenAnswer((_) async => {});

      await notificationService.scheduleNotification(food, 1, const TimeOfDay(hour: 10, minute: 0));

      verify(() => mockNotificationsPlugin.zonedSchedule(
            1,
            'Zbliża się termin ważności: Milk',
            any(),
            any(),
            any(),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          )).called(1);
    });

    test('scheduleNotification does not schedule if food id is null', () async {
      final food = FoodItem(
        id: null,
        name: 'Milk',
        dateAdded: DateTime.now(),
        expirationDate: DateTime.now().add(const Duration(days: 5)),
      );

      await notificationService.scheduleNotification(food, 1, const TimeOfDay(hour: 10, minute: 0));

      verifyNever(() => mockNotificationsPlugin.zonedSchedule(
            any(),
            any(),
            any(),
            any(),
            any(),
            androidScheduleMode: any(named: 'androidScheduleMode'),
            uiLocalNotificationDateInterpretation: any(named: 'uiLocalNotificationDateInterpretation'),
          ));
    });

    test('scheduleNotification does not schedule for past date', () async {
      final food = FoodItem(
        id: 1,
        name: 'Old Milk',
        dateAdded: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().subtract(const Duration(days: 5)),
      );

      await notificationService.scheduleNotification(food, 1, const TimeOfDay(hour: 10, minute: 0));

      verifyNever(() => mockNotificationsPlugin.zonedSchedule(
            any(),
            any(),
            any(),
            any(),
            any(),
            androidScheduleMode: any(named: 'androidScheduleMode'),
            uiLocalNotificationDateInterpretation: any(named: 'uiLocalNotificationDateInterpretation'),
          ));
    });

    test('cancelAllNotifications calls plugin cancelAll', () async {
      when(() => mockNotificationsPlugin.cancelAll()).thenAnswer((_) async => {});

      await notificationService.cancelAllNotifications();

      verify(() => mockNotificationsPlugin.cancelAll()).called(1);
    });

    test('cancelNotification calls plugin cancel with id', () async {
      when(() => mockNotificationsPlugin.cancel(any())).thenAnswer((_) async => {});

      await notificationService.cancelNotification(123);

      verify(() => mockNotificationsPlugin.cancel(123)).called(1);
    });
  });
}
