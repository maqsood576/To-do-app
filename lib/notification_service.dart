import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:flutter_timezone/flutter_timezone.dart'; // Changed import

import 'models/task_model.dart';

class NotificationService {
  NotificationService._privateConstructor();
  static final NotificationService instance =
      NotificationService._privateConstructor();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone(); // Changed
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);
  }

  int _notificationIdFromTaskId(String id) {
    return id.hashCode & 0x7FFFFFFF;
  }

  Future<void> scheduleTaskNotification(TaskModel task) async {
    if (task.dueDate == null) return;

    final scheduled = task.dueDate!.subtract(const Duration(hours: 1));
    if (scheduled.isBefore(DateTime.now())) return;

    final int notifId = _notificationIdFromTaskId(task.id);

    final tz.TZDateTime scheduledTz =
        tz.TZDateTime.from(scheduled, tz.local);

    final androidDetails = AndroidNotificationDetails(
      'task_channel_id',
      'Task Reminders',
      channelDescription: 'Remind before task due time',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'ticker',
    );

    final platformDetails = NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      notifId,
      'Task due soon',
      '${task.title} is due at ${_formatDateTime(task.dueDate!)}',
      scheduledTz,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelTaskNotificationById(String id) async {
    await _plugin.cancel(_notificationIdFromTaskId(id));
  }

  Future<void> cancelTaskNotification(TaskModel task) async {
    await cancelTaskNotificationById(task.id);
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}