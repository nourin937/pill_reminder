// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../data/app_store.dart';

// class MedicationService {
//   final supabase = Supabase.instance.client;

//   // 🔹 ADD MEDICATION
//   Future<void> addMedication(Medication med) async {
//     final user = supabase.auth.currentUser;
//     if (user == null) {
//       throw Exception("User not logged in");
//     }

//     await supabase.from('medications').insert(
//       med.toMap(user.id),
//     );
//   }

//   // 🔹 FETCH MEDICATIONS
//   Future<List<Medication>> fetchMedications() async {
//     final user = supabase.auth.currentUser;
//     if (user == null) return [];

//     final res = await supabase
//         .from('medications')
//         .select()
//         .eq('user_id', user.id)
//         .order('created_at');

//     final List list = res as List;

//     return list.map<Medication>((m) {
//       return Medication(
//         id: m['id'], // ✅ CRITICAL
//         name: m['name'],
//         frequencyType:
//             FrequencyType.values.byName(m['frequency_type']),
//         everyXDays: m['every_x_days'],
//         scheduleMode:
//             ScheduleMode.values.byName(m['schedule_mode']),
//         scheduleRows: (m['schedule_rows'] as List)
//             .map((e) => ScheduleRow(
//                   value: e['value'],
//                   dosage: (e['dosage'] as num).toDouble(),
//                 ))
//             .toList(),
//         notificationTimes:
//             List<String>.from(m['notification_times']),
//         notificationOn: m['notification_on'],
//         createdAt: DateTime.parse(m['created_at']),
//       );
//     }).toList();
//   }

//   // 🔹 DELETE MEDICATION (SECURE)
//   Future<void> deleteMedication(String medId) async {
//     final user = supabase.auth.currentUser;
//     if (user == null) {
//       throw Exception("User not logged in");
//     }

//     await supabase
//         .from('medications')
//         .delete()
//         .eq('id', medId)
//         .eq('user_id', user.id); // ✅ RLS SAFE
//   }
// }


import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/app_store.dart';

class MedicationService {
  final supabase = Supabase.instance.client;

  // 🔹 ADD MEDICATION
  Future<void> addMedication(Medication med) async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    await supabase.from('medications').insert(
      med.toMap(user.id),
    );
  }

  // 🔹 FETCH MEDICATIONS
  Future<List<Medication>> fetchMedications() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final res = await supabase
        .from('medications')
        .select()
        .eq('user_id', user.id)
        .order('created_at');

    final List list = res as List;

    return list.map<Medication>((m) {
      return Medication(
        id: m['id'], // ✅ CRITICAL
        name: m['name'],
        frequencyType:
            FrequencyType.values.byName(m['frequency_type']),
        everyXDays: m['every_x_days'],
        scheduleMode:
            ScheduleMode.values.byName(m['schedule_mode']),
        scheduleRows: (m['schedule_rows'] as List)
            .map((e) => ScheduleRow(
                  value: e['value'],
                  dosage: (e['dosage'] as num).toDouble(),
                ))
            .toList(),
        notificationTimes:
            List<String>.from(m['notification_times']),
        notificationOn: m['notification_on'],
        createdAt: DateTime.parse(m['created_at']),
      );
    }).toList();
  }

  // 🔹 DELETE MEDICATION (SECURE)
  Future<void> deleteMedication(String medId) async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    await supabase
        .from('medications')
        .delete()
        .eq('id', medId)
        .eq('user_id', user.id); // ✅ RLS SAFE
  }
}
