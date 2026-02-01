import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../services/medication_service.dart';

class PillsPage extends StatefulWidget {
  const PillsPage({super.key});

  @override
  State<PillsPage> createState() => _PillsPageState();
}

class _PillsPageState extends State<PillsPage> {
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

  @override
  Widget build(BuildContext context) {
    final meds = AppStore.instance.meds;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        title: const Text("Pills", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: meds.isEmpty
          ? const Center(
              child: Text(
                "No medicines yet",
                style: TextStyle(color: Colors.white60),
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
                      const Icon(
                        Icons.medication_outlined,
                        color: Color(0xFF4DBBFF),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Mode: ${m.scheduleMode.name}  |  Times: ${m.notificationTimes.join(", ")}",
                              style: const TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      ),

                      // ✅ DELETE (CLOUD + LOCAL)
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: Colors.white60,
                        onPressed: () async {
                          try {
                            // 🔹 DELETE FROM SUPABASE
                            if (m.id != null) {
                              await MedicationService()
                                  .deleteMedication(m.id!);
                            }

                            // 🔹 DELETE FROM LOCAL STORE
                            AppStore.instance.deleteMedication(i);
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text("Delete failed: $e"),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
