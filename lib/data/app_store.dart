// // import 'package:flutter/foundation.dart';

// // enum FrequencyType {
// //   everyDay,
// //   everyXDays,
// //   dayOfWeek,
// //   dayOfMonth,
// //   xDayEnableDisable,
// //   any,
// // }

// // enum ScheduleMode { label, time }

// // class ScheduleRow {
// //   ScheduleRow({
// //     required this.value,
// //     required this.dosage,
// //   });

// //   String value;
// //   double dosage;
// // }

// // class Medication {
// //   Medication({
// //     this.id, // ✅ SUPABASE ROW ID
// //     required this.name,
// //     required this.frequencyType,
// //     this.everyXDays,
// //     required this.scheduleMode,
// //     required this.scheduleRows,
// //     required this.notificationTimes,
// //     required this.notificationOn,
// //     required this.createdAt,
// //   });

// //   final String? id; // ✅ REQUIRED FOR DELETE
// //   final String name;
// //   final FrequencyType frequencyType;
// //   final int? everyXDays;
// //   final ScheduleMode scheduleMode;
// //   final List<ScheduleRow> scheduleRows;
// //   final List<String> notificationTimes;
// //   final bool notificationOn;
// //   final DateTime createdAt;

// //   // 🔹 SUPABASE MAP (INSERT ONLY)
// //   Map<String, dynamic> toMap(String userId) {
// //     return {
// //       'user_id': userId,
// //       'name': name,
// //       'frequency_type': frequencyType.name,
// //       'every_x_days': everyXDays,
// //       'schedule_mode': scheduleMode.name,
// //       'schedule_rows': scheduleRows
// //           .map((e) => {
// //                 'value': e.value,
// //                 'dosage': e.dosage,
// //               })
// //           .toList(),
// //       'notification_times': notificationTimes,
// //       'notification_on': notificationOn,
// //       'created_at': createdAt.toIso8601String(),
// //     };
// //   }
// // }

// // class AppStore extends ChangeNotifier {
// //   static final AppStore instance = AppStore._();
// //   AppStore._();

// //   final List<Medication> _meds = [];

// //   List<Medication> get meds => List.unmodifiable(_meds);

// //   void addMedication(Medication med) {
// //     _meds.add(med);
// //     notifyListeners();
// //   }

// //   void deleteMedication(int index) {
// //     _meds.removeAt(index);
// //     notifyListeners();
// //   }

// //   void clear() {
// //     _meds.clear();
// //     notifyListeners();
// //   }
// // }


// import 'package:flutter/foundation.dart';

// enum FrequencyType {
//   everyDay,
//   everyXDays,
//   dayOfWeek,
//   dayOfMonth,
//   xDayEnableDisable,
//   any,
// }

// enum ScheduleMode { label, time }

// class ScheduleRow {
//   ScheduleRow({
//     required this.value,
//     required this.dosage,
//   });

//   String value;
//   double dosage;
// }

// class Medication {
//   Medication({
//     this.id,
//     required this.name,
//     required this.frequencyType,
//     this.everyXDays,
//     required this.scheduleMode,
//     required this.scheduleRows,
//     required this.notificationMap,
//     required this.notificationOn,
//     required this.createdAt,
//   });

//   final String? id;
//   final String name;
//   final FrequencyType frequencyType;
//   final int? everyXDays;
//   final ScheduleMode scheduleMode;
//   final List<ScheduleRow> scheduleRows;

//   /// 🔔 time → label
//   /// "07:00" : "After Breakfast"
//   final Map<String, String> notificationMap;

//   final bool notificationOn;
//   final DateTime createdAt;

//   Map<String, dynamic> toMap(String userId) {
//     return {
//       'user_id': userId,
//       'name': name,
//       'frequency_type': frequencyType.name,
//       'every_x_days': everyXDays,
//       'schedule_mode': scheduleMode.name,
//       'schedule_rows': scheduleRows
//           .map((e) => {
//                 'value': e.value,
//                 'dosage': e.dosage,
//               })
//           .toList(),
//       'notification_map': notificationMap, // ✅ NEW
//       'notification_on': notificationOn,
//       'created_at': createdAt.toIso8601String(),
//     };
//   }
// }

// class AppStore extends ChangeNotifier {
//   static final AppStore instance = AppStore._();
//   AppStore._();

//   final List<Medication> _meds = [];

//   List<Medication> get meds => List.unmodifiable(_meds);

//   void addMedication(Medication med) {
//     _meds.add(med);
//     notifyListeners();
//   }

//   void deleteMedication(int index) {
//     _meds.removeAt(index);
//     notifyListeners();
//   }

//   void clear() {
//     _meds.clear();
//     notifyListeners();
//   }
// }

import 'package:flutter/foundation.dart';

enum FrequencyType {
  everyDay,
  everyXDays,
  dayOfWeek,
  dayOfMonth,
  xDayEnableDisable,
  any,
}

enum ScheduleMode { label, time }

class ScheduleRow {
  ScheduleRow({
    required this.value,
    required this.dosage,
  });

  final String value;
  final double dosage;
}

class Medication {
  Medication({
    this.id,
    required this.name,
    required this.frequencyType,
    this.everyXDays,
    required this.scheduleMode,
    required this.scheduleRows,
    required this.notificationTimes,
    required this.notificationOn,
    required this.createdAt,
  });

  final String? id;
  final String name;
  final FrequencyType frequencyType;
  final int? everyXDays;
  final ScheduleMode scheduleMode;
  final List<ScheduleRow> scheduleRows;
  final List<String> notificationTimes; // ✅ KEEP THIS
  final bool notificationOn;
  final DateTime createdAt;

  Map<String, dynamic> toMap(String userId) {
    return {
      'user_id': userId,
      'name': name,
      'frequency_type': frequencyType.name,
      'every_x_days': everyXDays,
      'schedule_mode': scheduleMode.name,
      'schedule_rows': scheduleRows
          .map((e) => {
                'value': e.value,
                'dosage': e.dosage,
              })
          .toList(),
      'notification_times': notificationTimes,
      'notification_on': notificationOn,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._();
  AppStore._();

  final List<Medication> _meds = [];

  List<Medication> get meds => List.unmodifiable(_meds);

  void addMedication(Medication med) {
    _meds.add(med);
    notifyListeners();
  }

  void deleteMedication(int index) {
    _meds.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _meds.clear();
    notifyListeners();
  }
}
