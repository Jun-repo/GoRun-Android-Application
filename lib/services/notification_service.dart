import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_run/models/reminders.dart';
import 'package:go_run/utils/reminder_database_helper.dart';
import 'package:timezone/data/latest.dart' as tzl;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzl.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Manila')); // Set to PH local time

    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        // Handle tap here
      },
    );

    // Request runtime permissions
    if (Platform.isAndroid) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    final dbHelper = ReminderDatabaseHelper.instance;

    if (reminder.id != null) {
      // Update existing reminder
      await dbHelper.updateReminder(reminder);
    } else {
      // Insert new reminder
      final newId = await dbHelper.insertReminder(reminder);
      reminder = reminder.copyWith(id: newId);
    }

    await _scheduleAllNotifications();
  }

  Future<void> _scheduleAllNotifications() async {
    final dbHelper = ReminderDatabaseHelper.instance;
    final reminders = await dbHelper.getReminders();
    await _notificationsPlugin.cancelAll();
    for (final reminder in reminders) {
      await _scheduleNotificationForReminder(reminder);
    }
  }

  Future<void> _scheduleNotificationForReminder(Reminder reminder) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'reminder_channel',
          'Workout Reminders',
          channelDescription: 'Notifications for workout reminders',
          icon: 'ic_notification',
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          fullScreenIntent: true,
          sound: RawResourceAndroidNotificationSound('fast_alarm_for_morning'),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    if (reminder.repeatWeekly) {
      for (int i = 0; i < reminder.days.length; i++) {
        if (reminder.days[i]) {
          final now = tz.TZDateTime.now(tz.local);
          var scheduledDate = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day,
            reminder.time.hour,
            reminder.time.minute,
          );
          while (scheduledDate.weekday != i + 1 ||
              scheduledDate.isBefore(now)) {
            scheduledDate = scheduledDate.add(const Duration(days: 1));
          }

          await _notificationsPlugin.zonedSchedule(
            DateTime.now().millisecondsSinceEpoch %
                2147483647, // Unique small ID
            'Workout Reminder',
            'Time for your scheduled workout!',
            scheduledDate,
            platformDetails,
            androidScheduleMode: AndroidScheduleMode.exact,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } else {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        reminder.time.hour,
        reminder.time.minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notificationsPlugin.zonedSchedule(
        DateTime.now().millisecondsSinceEpoch, // Unique ID
        'Workout Reminder',
        'Time for your scheduled workout!',
        scheduledDate,
        platformDetails,

        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.exact,
      );
    }
  }

  Future<void> scheduleTrialNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'trial_channel',
          'Subscription Trial',
          channelDescription: 'Notifications for subscription trial reminders',
          icon: 'ic_notification',
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          fullScreenIntent: true,
          sound: RawResourceAndroidNotificationSound('fast_alarm_for_morning'),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tzScheduledDate,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exact,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
