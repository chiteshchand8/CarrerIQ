import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap
        print('Notification tapped: ${response.payload}');
      },
    );

    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> showResumeUploadReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'resume_reminder',
      'Resume Upload Reminders',
      channelDescription: 'Notifications to remind you to upload your resume',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      1,
      'Upload Your Resume! 📄',
      'Get AI-powered insights and find your perfect job match today!',
      details,
      payload: 'resume_upload',
    );
  }

  Future<void> showJobSearchReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'job_search',
      'Job Search Reminders',
      channelDescription: 'Notifications about new job opportunities',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      2,
      'New Job Opportunities! 🎯',
      'Discover your dream job now. Your perfect career is waiting!',
      details,
      payload: 'job_search',
    );
  }

  Future<void> scheduleResumeReminder({required Duration delay}) async {
    const androidDetails = AndroidNotificationDetails(
      'resume_reminder',
      'Resume Upload Reminders',
      channelDescription: 'Notifications to remind you to upload your resume',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      3,
      'Don\'t Forget! 📋',
      'Upload your resume to unlock personalized job recommendations',
      tz.TZDateTime.now(tz.local).add(delay),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'scheduled_resume',
    );
  }

  Future<void> scheduleJobReminder({required Duration delay}) async {
    const androidDetails = AndroidNotificationDetails(
      'job_search',
      'Job Search Reminders',
      channelDescription: 'Notifications about new job opportunities',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      4,
      'Your Dream Job Awaits! 💼',
      'Check out the latest job postings matching your skills',
      tz.TZDateTime.now(tz.local).add(delay),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'scheduled_job',
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> checkAndSendReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final hasUploadedResume = prefs.getBool('has_uploaded_resume') ?? false;
    final lastReminderDate = prefs.getString('last_reminder_date');
    final today = DateTime.now().toString().substring(0, 10);

    // Don't send reminders more than once per day
    if (lastReminderDate == today) return;

    if (!hasUploadedResume) {
      await showResumeUploadReminder();
    } else {
      await showJobSearchReminder();
    }

    await prefs.setString('last_reminder_date', today);
  }

  Future<void> markResumeUploaded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_uploaded_resume', true);
  }
}
