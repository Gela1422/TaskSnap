import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Inicializar Timezone REAL
  static Future<void> initializeTimezone() async {
    tz.initializeTimeZones();

    // Android no devuelve un nombre real de zona horaria → forzamos América/México
    try {
      tz.setLocalLocation(tz.getLocation('America/Mexico_City'));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  // Inicializar notificaciones
  static Future<void> initializeNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);
  }

  static Future<void> scheduleTaskNotification({
    required String taskId,
    required String title,
    required DateTime deadline,
  }) async {
    // 1 HORA antes
    final DateTime scheduledDate = deadline.subtract(const Duration(hours: 1));

    // Si ya pasó, no se programa
    if (scheduledDate.isBefore(DateTime.now())) return;

    final int notificationId = taskId.hashCode.abs();

    await _notifications.zonedSchedule(
      notificationId,
      "Tu tarea está por vencer",
      "$title vence en 1 hora",
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Tareas',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
