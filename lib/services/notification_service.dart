import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    print('Initializing NotificationService...');
    
    // Initialize timezone
    tz.initializeTimeZones();

    // Android settings
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/launcher_icon');

    // iOS settings
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      print('Requesting Android notification permissions...');
      final granted = await androidImplementation.requestNotificationsPermission();
      print('Android notification permission granted: $granted');
    } else {
      print('Android implementation not available');
    }
    
    print('NotificationService initialized successfully!');
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to drink screen
    // Handle notification tap - navigate to drink screen
    // TODO: Navigate to drink screen or add water
  }

  Future<void> scheduleDrinkReminders({
    required String startTime,
    required String endTime,
    required String interval,
  }) async {
    print('Scheduling drink reminders...');
    print('Start time: $startTime, End time: $endTime, Interval: $interval');
    
    // Use the new daily recurring method
    await scheduleDailyRecurringNotifications(
      startTime: startTime,
      endTime: endTime,
      interval: interval,
    );
    
    print('Drink reminders scheduled successfully!');
  }



  RepeatInterval _parseIntervalToRepeatInterval(String interval) {
    if (interval.toLowerCase().contains('hour')) {
      final hours = int.tryParse(interval.toLowerCase().replaceAll('hour', '').replaceAll('s', '').trim()) ?? 1;
      if (hours == 1) return RepeatInterval.hourly;
      if (hours == 24) return RepeatInterval.daily;
      return RepeatInterval.daily; // Default to daily for other hour values
    } else if (interval.toLowerCase().contains('min')) {
      // For minute intervals, use hourly to avoid too frequent notifications
      // The actual interval will be handled by the scheduling logic
      return RepeatInterval.hourly;
    } else {
      return RepeatInterval.daily; // Default
    }
  }

  Future<void> _scheduleNotificationsWithInterval(String startTime, String endTime, String interval) async {
    // Parse interval to minutes
    int intervalMinutes = _parseIntervalToMinutes(interval);
    print('Interval in minutes: $intervalMinutes');
    
    // Parse start and end times
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');
    final startHour = int.parse(startParts[0]);
    final startMinute = int.parse(startParts[1]);
    final endHour = int.parse(endParts[0]);
    final endMinute = int.parse(endParts[1]);
    
    print('Start: $startHour:$startMinute, End: $endHour:$endMinute');
    
    // Schedule notifications every interval minutes between start and end time
    int notificationId = 1;
    final now = DateTime.now();
    
    // Tính tổng số phút từ start đến end
    int startTotalMinutes = startHour * 60 + startMinute;
    int endTotalMinutes = endHour * 60 + endMinute;
    
    print('Start total minutes: $startTotalMinutes, End total minutes: $endTotalMinutes');
    
    for (int totalMinutes = startTotalMinutes; totalMinutes <= endTotalMinutes; totalMinutes += intervalMinutes) {
      int hour = totalMinutes ~/ 60;
      int minute = totalMinutes % 60;
      
      final scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
      print('Scheduling notification for: ${scheduledTime.toString()}');
      
      // If time has passed today, schedule for tomorrow
      if (scheduledTime.isBefore(now)) {
        final tomorrowTime = scheduledTime.add(const Duration(days: 1));
        print('Time passed, scheduling for tomorrow: ${tomorrowTime.toString()}');
        await _scheduleNotification(
          id: notificationId++,
          hour: tomorrowTime.hour,
          minute: tomorrowTime.minute,
          title: 'Water Genie',
          body: "It's time to drink water! 💦",
          payload: 'drink_water',
        );
      } else {
        print('Scheduling for today: ${scheduledTime.toString()}');
        await _scheduleNotification(
          id: notificationId++,
          hour: hour,
          minute: minute,
          title: 'Water Genie',
          body: "It's time to drink water! 💦",
          payload: 'drink_water',
        );
      }
    }
  }
  
  int _parseIntervalToMinutes(String interval) {
    if (interval.toLowerCase().contains('hour')) {
      final hours = int.tryParse(interval.toLowerCase().replaceAll('hour', '').replaceAll('s', '').trim()) ?? 1;
      return hours * 60;
    } else if (interval.toLowerCase().contains('min')) {
      final minutes = int.tryParse(interval.toLowerCase().replaceAll('min', '').trim()) ?? 30;
      return minutes;
    } else {
      return 60; // Default to 1 hour
    }
  }



  Future<void> _scheduleNotification({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  }) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

    // If time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    print('Scheduling notification ID: $id for ${scheduledDate.toString()}');

    // Android notification details
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'drink_reminders',
      'Drink Reminders',
      channelDescription: 'Reminders to drink water',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/launcher_icon',
      color: Color(0xFF3B9CF7),
      actions: [
        AndroidNotificationAction('drink', 'Drink'),
        AndroidNotificationAction('dismiss', 'Dismiss'),
      ],
    );

    // iOS notification details
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'drink_reminders',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      print('Attempting to schedule with zonedSchedule...');
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      print('Successfully scheduled notification ID: $id');
    } catch (e) {
      print('Error with zonedSchedule: $e');
      print('Falling back to Future.delayed...');
      
      // Tính delay từ bây giờ đến thời gian lên lịch
      final delay = scheduledDate.difference(now);
      print('Delay: ${delay.inSeconds} seconds');
      
      if (delay.inSeconds > 0) {
        // Sử dụng Future.delayed để lên lịch
        Future.delayed(delay, () async {
          await _notifications.show(
            id,
            title,
            body,
            details,
            payload: payload,
          );
          print('Notification shown after delay for ID: $id');
          
          // Schedule next day's notification
          _scheduleNextDayNotification(id, hour, minute);
        });
        print('Scheduled with Future.delayed for ID: $id');
      } else {
        // Nếu thời gian đã qua, hiển thị ngay
        await _notifications.show(
          id,
          title,
          body,
          details,
          payload: payload,
        );
        print('Notification shown immediately for ID: $id');
        
        // Schedule next day's notification
        _scheduleNextDayNotification(id, hour, minute);
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Debug method to check pending notifications
  Future<void> debugPendingNotifications() async {
    final pending = await getPendingNotifications();
    print('=== PENDING NOTIFICATIONS ===');
    print('Total pending: ${pending.length}');
    for (var notification in pending) {
      print('ID: ${notification.id}, Title: ${notification.title}, Body: ${notification.body}');
    }
    print('=============================');
  }



  // Schedule daily recurring notifications
  Future<void> scheduleDailyRecurringNotifications({
    required String startTime,
    required String endTime,
    required String interval,
  }) async {
    print('Scheduling daily recurring notifications...');
    
    // Cancel existing notifications
    await cancelAllNotifications();
    
    // Parse interval to minutes
    int intervalMinutes = _parseIntervalToMinutes(interval);
    
    // Parse start and end times
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');
    final startHour = int.parse(startParts[0]);
    final startMinute = int.parse(startParts[1]);
    final endHour = int.parse(endParts[0]);
    final endMinute = int.parse(endParts[1]);
    
    // Calculate total minutes
    int startTotalMinutes = startHour * 60 + startMinute;
    int endTotalMinutes = endHour * 60 + endMinute;
    
    print('Daily schedule: $startTime to $endTime, every $intervalMinutes minutes');
    
    // Schedule notifications for today
    int notificationId = 1;
    final now = DateTime.now();
    
    for (int totalMinutes = startTotalMinutes; totalMinutes <= endTotalMinutes; totalMinutes += intervalMinutes) {
      int hour = totalMinutes ~/ 60;
      int minute = totalMinutes % 60;
      
      var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      // If time has passed today, schedule for tomorrow
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }
      
      final delay = scheduledTime.difference(now);
      print('Scheduling notification $notificationId for ${scheduledTime.toString()} (delay: ${delay.inSeconds}s)');
      
      // Use zonedSchedule for better reliability
      await _scheduleNotification(
        id: notificationId,
        hour: scheduledTime.hour,
        minute: scheduledTime.minute,
        title: 'Water Genie',
        body: "It's time to drink water! 💦",
        payload: 'drink_water',
      );
      
      notificationId++;
    }
  }
  
  Future<void> _showDrinkNotification(int id) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'drink_reminders',
      'Drink Reminders',
      channelDescription: 'Reminders to drink water',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/launcher_icon',
      color: Color(0xFF3B9CF7),
      actions: [
        AndroidNotificationAction('drink', 'Drink'),
        AndroidNotificationAction('dismiss', 'Dismiss'),
      ],
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'drink_reminders',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      'Water Genie',
      "It's time to drink water! 💦",
      details,
      payload: 'drink_water',
    );
    print('Drink notification shown for ID: $id');
  }
  
  void _scheduleNextDayNotification(int id, int hour, int minute) {
    // Schedule notification for next day at the same time
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final nextDayTime = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, hour, minute);
    
    final delay = nextDayTime.difference(now);
    print('Scheduling next day notification $id for ${nextDayTime.toString()} (delay: ${delay.inSeconds}s)');
    
    Future.delayed(delay, () async {
      await _showDrinkNotification(id);
      // Continue the cycle
      _scheduleNextDayNotification(id, hour, minute);
    });
  }

}
