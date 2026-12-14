import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class BusNotificationService {
  BusNotificationService._();
  static final BusNotificationService instance = BusNotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
  }

  Future<void> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  Future<void> showApproaching({
    required int id,
    required String line,
    required String stopName,
    required int distanceMeters,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'bus_arrivals',
        'Пристигащи автобуси',
        channelDescription: 'Известия, когато автобус наближава любима спирка',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      id: id,
      title: 'Автобус ' + line + ' наближава',
      body: stopName + ' • на около ' + distanceMeters.toString() + ' м от спирката',
      notificationDetails: details,
    );
  }
}
