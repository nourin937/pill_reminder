// import 'package:flutter/material.dart';
// import '../data/app_store.dart';
// import 'register_medication_page.dart';

// class TaskPage extends StatefulWidget {
//   const TaskPage({super.key});

//   @override
//   State<TaskPage> createState() => _TaskPageState();
// }

// class _TaskPageState extends State<TaskPage> {
//   @override
//   void initState() {
//     super.initState();
//     AppStore.instance.addListener(_onStoreChanged);
//   }

//   @override
//   void dispose() {
//     AppStore.instance.removeListener(_onStoreChanged);
//     super.dispose();
//   }

//   void _onStoreChanged() {
//     if (mounted) setState(() {});
//   }

//   String _weekdayShort(int w) {
//     const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
//     return names[(w - 1).clamp(0, 6)];
//   }

//   @override
//   Widget build(BuildContext context) {
//     final meds = AppStore.instance.meds;
//     final now = DateTime.now();
//     final dateText = "${now.year}\n${now.month} / ${now.day} (${_weekdayShort(now.weekday)})";

//     return Scaffold(
//       backgroundColor: const Color(0xFF0F1115),
//       body: SafeArea(
//         child: Column(
//           children: [
//             const SizedBox(height: 18),
//             const Text(
//               "Task",
//               style: TextStyle(
//                 fontSize: 34,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 20),

//             // Date capsule (like screenshot)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 18),
//               child: Row(
//                 children: [
//                   const Icon(Icons.calendar_month, color: Colors.white70, size: 28),
//                   const SizedBox(width: 10),
//                   const Text("None", style: TextStyle(color: Colors.white54)),
//                   const Spacer(),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(color: const Color(0xFF4DBBFF), width: 2),
//                     ),
//                     child: Text(
//                       dateText,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 30),

//             Expanded(
//               child: meds.isEmpty
//                   ? Center(
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Text(
//                             "The medication has not been registered.",
//                             style: TextStyle(color: Colors.white70, fontSize: 18),
//                             textAlign: TextAlign.center,
//                           ),
//                           const SizedBox(height: 18),
//                           _addButton(context),
//                         ],
//                       ),
//                     )
//                   : ListView.builder(
//                       padding: const EdgeInsets.all(16),
//                       itemCount: meds.length,
//                       itemBuilder: (context, i) {
//                         final m = meds[i];
//                         return Container(
//                           margin: const EdgeInsets.only(bottom: 12),
//                           padding: const EdgeInsets.all(14),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF1A1D22),
//                             borderRadius: BorderRadius.circular(14),
//                             border: Border.all(color: const Color(0xFF2A2F36)),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.medication_outlined, color: Color(0xFF4DBBFF)),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(m.name,
//                                         style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       "Times: ${m.notificationTimes.join(", ")}",
//                                       style: const TextStyle(color: Colors.white60),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Icon(m.notificationOn ? Icons.notifications_active : Icons.notifications_off,
//                                   color: m.notificationOn ? Colors.greenAccent : Colors.white38),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),

//       // floating add button (like screenshot)
//       floatingActionButton: meds.isEmpty
//           ? null
//           : _addButton(context),
//       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//     );
//   }

//   Widget _addButton(BuildContext context) {
//     return SizedBox(
//       height: 54,
//       child: ElevatedButton.icon(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF4DBBFF),
//           foregroundColor: Colors.black,
//           shape: const StadiumBorder(),
//           padding: const EdgeInsets.symmetric(horizontal: 22),
//         ),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const RegisterMedicationPage()),
//           );
//         },
//         icon: const Icon(Icons.edit),
//         label: const Text("Add", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import '../data/app_store.dart';
import 'register_medication_page.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    AppStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    AppStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  String _weekdayShort(int w) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(w - 1).clamp(0, 6)];
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        // Dark theme for date picker
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4DBBFF),
              surface: Color(0xFF1A1D22),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF0F1115),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meds = AppStore.instance.meds;

    final d = _selectedDate;
    final dateText = "${d.year}\n${d.month} / ${d.day} (${_weekdayShort(d.weekday)})";

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            const Text(
              "Task",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            // ✅ CLICKABLE DATE BOX (opens calendar)
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF4DBBFF), width: 2),
                ),
                child: Text(
                  dateText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: meds.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "The medication has not been registered.",
                            style: TextStyle(color: Colors.white70, fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          _addButton(context),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: meds.length,
                      itemBuilder: (context, i) {
                        final m = meds[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1D22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF2A2F36)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.medication_outlined, color: Color(0xFF4DBBFF)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Times: ${m.notificationTimes.join(", ")}",
                                      style: const TextStyle(color: Colors.white60),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                m.notificationOn ? Icons.notifications_active : Icons.notifications_off,
                                color: m.notificationOn ? Colors.greenAccent : Colors.white38,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: meds.isEmpty ? null : _addButton(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _addButton(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4DBBFF),
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterMedicationPage()),
          );
        },
        icon: const Icon(Icons.edit),
        label: const Text("Add", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
