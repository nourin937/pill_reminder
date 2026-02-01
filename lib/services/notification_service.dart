// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import '../data/app_store.dart';

// class NotificationService {
//   static final _plugin = FlutterLocalNotificationsPlugin();

//   static Future<void> init() async {
//     const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const settings = InitializationSettings(android: android);
//     await _plugin.initialize(settings);
//   }

//   static Future<void> scheduleMedication(Medication med) async {
//     if (!med.notificationOn) return;

//     for (final entry in med.notificationMap.entries) {
//       final time = entry.key;
//       final label = entry.value;

//       final parts = time.split(':');
//       final hour = int.parse(parts[0]);
//       final minute = int.parse(parts[1]);

//       final now = DateTime.now();
//       final scheduled = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         hour,
//         minute,
//       );

//       await _plugin.zonedSchedule(
//         scheduled.hashCode,
//         med.name,
//         "$label • $time", // ✅ LABEL + TIME
//         scheduled,
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'med_channel',
//             'Medication Reminder',
//             importance: Importance.max,
//             priority: Priority.high,
//           ),
//         ),
//         androidAllowWhileIdle: true,
//         uiLocalNotificationDateInterpretation:
//             UILocalNotificationDateInterpretation.absoluteTime,
//       );
//     }
//   }
// }
