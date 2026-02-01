import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../data/app_store.dart';
import'../services/medication_service.dart';

class RegisterMedicationPage extends StatefulWidget {
  const RegisterMedicationPage({super.key});

  @override
  State<RegisterMedicationPage> createState() => _RegisterMedicationPageState();
}

class _RegisterMedicationPageState extends State<RegisterMedicationPage> {
  final _nameCtrl = TextEditingController();

  FrequencyType _freq = FrequencyType.everyDay;

  // Frequency configs
  int _everyXDays = 2;
  final Set<int> _daysOfWeek = {}; // 1..7 (Mon..Sun)
  final Set<int> _daysOfMonth = {}; // 1..31
  int _enableDays = 1;
  int _disableDays = 1;

  ScheduleMode _mode = ScheduleMode.label;

  List<ScheduleRow> _scheduleRows = [
    ScheduleRow(value: "After Breakfast", dosage: 1.0),
    ScheduleRow(value: "After Lunch", dosage: 1.0),
    ScheduleRow(value: "After Dinner", dosage: 1.0),
  ];

  final List<String> _notifyTimes = ["07:00", "13:00", "19:00"];
  bool _notificationOn = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ---------- UI helpers ----------
  static const bg = Color(0xFF0F1115);
  static const card = Color(0xFF1A1D22);
  static const border = Color(0xFF4DBBFF);
  static const line = Color(0xFF2A2F36);

  Widget _sectionTitle(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1.5),
        color: Colors.transparent,
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
      ),
    );
  }

  BoxDecoration _box() => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.2),
      );

  Widget _pillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ---------- dosage list (0.5 to 10.0) ----------
  List<double> get _dosageValues {
    final list = <double>[];
    for (int i = 1; i <= 20; i++) {
      list.add(i * 0.5); // 0.5 .. 10.0
    }
    return list;
  }

  // ---------- actions ----------
  Future<void> _addNotificationTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked == null) return;

    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    final formatted = "$hh:$mm";

    setState(() => _notifyTimes.add(formatted));
  }

  // ✅ Schedule add/edit (label OR time)
  Future<void> _addOrEditSchedule({int? index}) async {
    final isEdit = index != null;
    double dosage = isEdit ? _scheduleRows[index].dosage : 1.0;

    final labelCtrl = TextEditingController(
      text: isEdit ? _scheduleRows[index].value : "",
    );

    TimeOfDay timeOfDay = TimeOfDay.now();
    if (isEdit && _mode == ScheduleMode.time) {
      final parts = _scheduleRows[index].value.split(":");
      if (parts.length == 2) {
        timeOfDay = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? timeOfDay.hour,
          minute: int.tryParse(parts[1]) ?? timeOfDay.minute,
        );
      }
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            String timeText() =>
                "${timeOfDay.hour.toString().padLeft(2, "0")}:${timeOfDay.minute.toString().padLeft(2, "0")}";

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Schedule",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _pillChip(_mode == ScheduleMode.label ? "Label" : "Time"),
                            const SizedBox(height: 8),

                            if (_mode == ScheduleMode.time)
                              InkWell(
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: ctx,
                                    initialTime: timeOfDay,
                                  );
                                  if (picked != null) {
                                    setSheet(() => timeOfDay = picked);
                                  }
                                },
                                child: Container(
                                  height: 55,
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2B3038),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    timeText(),
                                    style: const TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                ),
                              )
                            else
                              TextField(
                                controller: labelCtrl,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFF2B3038),
                                  hintText: "After Breakfast",
                                  hintStyle: const TextStyle(color: Colors.white38),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      SizedBox(
                        width: 130,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _pillChip("Dosage"),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<double>(
                              value: dosage,
                              dropdownColor: const Color(0xFF2B3038),
                              items: _dosageValues
                                  .map((v) => DropdownMenuItem(
                                        value: v,
                                        child: Text(
                                          v.toStringAsFixed(v % 1 == 0 ? 0 : 1),
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (v) => dosage = v ?? 1.0,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFF2B3038),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Close"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4DBBFF),
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            String val;
                            if (_mode == ScheduleMode.time) {
                              val = timeText();
                            } else {
                              val = labelCtrl.text.trim();
                              if (val.isEmpty) return;
                            }

                            setState(() {
                              if (isEdit) {
                                _scheduleRows[index!] = ScheduleRow(value: val, dosage: dosage);
                              } else {
                                _scheduleRows.add(ScheduleRow(value: val, dosage: dosage));
                              }
                            });

                            Navigator.pop(ctx);
                          },
                          child: Text(isEdit ? "Update" : "Add",
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------- Frequency popups (like screenshots) ----------
  Future<void> _openEveryXDaysPicker() async {
    int temp = _everyXDays;

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheet) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Every X days",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),

                SizedBox(
                  height: 140,
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoPicker(
                          itemExtent: 40,
                          scrollController: FixedExtentScrollController(initialItem: temp - 1),
                          onSelectedItemChanged: (i) => setSheet(() => temp = i + 1),
                          children: List.generate(
                            365,
                            (i) => Center(
                              child: Text(
                                "${i + 1}",
                                style: const TextStyle(color: Colors.white, fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Text("Day", style: TextStyle(color: Colors.white70, fontSize: 18)),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4DBBFF),
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() => _everyXDays = temp);
                      Navigator.pop(ctx);
                    },
                    child: const Text("Close", style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Future<void> _openDayOfWeekPicker() async {
    final temp = Set<int>.from(_daysOfWeek);

    const names = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun'};

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(builder: (ctx, setSheet) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Day of the Week",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),

                ...List.generate(7, (i) {
                  final day = i + 1;
                  return CheckboxListTile(
                    value: temp.contains(day),
                    onChanged: (v) {
                      setSheet(() {
                        if (v == true) {
                          temp.add(day);
                        } else {
                          temp.remove(day);
                        }
                      });
                    },
                    activeColor: border,
                    checkColor: Colors.black,
                    title: Text(names[day]!, style: const TextStyle(color: Colors.white)),
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                }),

                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4DBBFF),
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() {
                        _daysOfWeek
                          ..clear()
                          ..addAll(temp);
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text("Close", style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            );
          }),
        );
      },
    );
  }

  Future<void> _openDayOfMonthPicker() async {
    final temp = Set<int>.from(_daysOfMonth);

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(builder: (ctx, setSheet) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Day of Month",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),

                SizedBox(
                  height: 320,
                  child: ListView.builder(
                    itemCount: 31,
                    itemBuilder: (_, i) {
                      final d = i + 1;
                      return CheckboxListTile(
                        value: temp.contains(d),
                        onChanged: (v) {
                          setSheet(() {
                            if (v == true) {
                              temp.add(d);
                            } else {
                              temp.remove(d);
                            }
                          });
                        },
                        activeColor: border,
                        checkColor: Colors.black,
                        title: Text("$d", style: const TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4DBBFF),
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() {
                        _daysOfMonth
                          ..clear()
                          ..addAll(temp);
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text("Close", style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            );
          }),
        );
      },
    );
  }

  Future<void> _openEnableDisablePicker() async {
    int tempEnable = _enableDays;
    int tempDisable = _disableDays;

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheet) {
          Widget wheel({required int value, required ValueChanged<int> onChange}) {
            return SizedBox(
              height: 140,
              width: 120,
              child: CupertinoPicker(
                itemExtent: 40,
                scrollController: FixedExtentScrollController(initialItem: value - 1),
                onSelectedItemChanged: (i) => onChange(i + 1),
                children: List.generate(
                  365,
                  (i) => Center(
                    child: Text(
                      "${i + 1}",
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("X day Enable/X day Disable",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        _pillChip("Enable"),
                        const SizedBox(height: 8),
                        wheel(
                          value: tempEnable,
                          onChange: (v) => setSheet(() => tempEnable = v),
                        ),
                        const SizedBox(height: 6),
                        const Text("Day", style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                    Column(
                      children: [
                        _pillChip("Disable"),
                        const SizedBox(height: 8),
                        wheel(
                          value: tempDisable,
                          onChange: (v) => setSheet(() => tempDisable = v),
                        ),
                        const SizedBox(height: 6),
                        const Text("Day", style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4DBBFF),
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() {
                        _enableDays = tempEnable;
                        _disableDays = tempDisable;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text("Close", style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Future<void> _onFrequencyChanged(FrequencyType newFreq) async {
    setState(() => _freq = newFreq);

    // open popup 
    if (newFreq == FrequencyType.everyXDays) {
      await _openEveryXDaysPicker();
    } else if (newFreq == FrequencyType.dayOfWeek) {
      await _openDayOfWeekPicker();
    } else if (newFreq == FrequencyType.dayOfMonth) {
      await _openDayOfMonthPicker();
    } else if (newFreq == FrequencyType.xDayEnableDisable) {
      await _openEnableDisablePicker();
    }
  }

  String _freqSummary() {
    switch (_freq) {
      case FrequencyType.everyDay:
        return "Everyday";
      case FrequencyType.everyXDays:
        return "Every $_everyXDays day(s)";
      case FrequencyType.dayOfWeek:
        if (_daysOfWeek.isEmpty) return "No day selected";
        const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final list = _daysOfWeek.toList()..sort();
        return list.map((d) => names[d - 1]).join(", ");
      case FrequencyType.dayOfMonth:
        if (_daysOfMonth.isEmpty) return "No day selected";
        final list = _daysOfMonth.toList()..sort();
        return list.take(8).join(", ") + (list.length > 8 ? "..." : "");
      case FrequencyType.xDayEnableDisable:
        return "Enable $_enableDays day(s) / Disable $_disableDays day(s)";
      case FrequencyType.any:
        return "Any";
    }
  }

//--------save-----------
 Future<void> _save() async {
  final name = _nameCtrl.text.trim();

  if (name.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Medication name required")),
    );
    return;
  }

  final med = Medication(
    name: name,
    frequencyType: _freq,
    everyXDays: _freq == FrequencyType.everyXDays ? _everyXDays : null,
    scheduleMode: _mode,
    scheduleRows: List.from(_scheduleRows),
    notificationTimes: List.from(_notifyTimes),
    notificationOn: _notificationOn,
    createdAt: DateTime.now(),
  );

  try {
    // 🔹 SAVE TO SUPABASE
    await MedicationService().addMedication(med);

    // 🔹 ALSO ADD TO LOCAL STORE 
    AppStore.instance.addMedication(med);

    if (!mounted) return;
    Navigator.pop(context);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Save failed: $e")),
    );
  }
}



  // ---------- schedule mode example line ----------
  String _modeExample() {
    if (_mode == ScheduleMode.time) {
      return " 08:00 ・ 13:00 ・ 18:00";
    }
    return "After Breakfast ・ After Lunch ・ After Dinner";
  }

  void _switchScheduleMode(ScheduleMode newMode) {
    setState(() {
      _mode = newMode;

      // reset schedules when switching mode
      if (_mode == ScheduleMode.time) {
        _scheduleRows = [
          ScheduleRow(value: "07:00", dosage: 1.0),
          ScheduleRow(value: "13:00", dosage: 1.0),
          ScheduleRow(value: "19:00", dosage: 1.0),
        ];
      } else {
        _scheduleRows = [
          ScheduleRow(value: "After Breakfast", dosage: 1.0),
          ScheduleRow(value: "After Lunch", dosage: 1.0),
          ScheduleRow(value: "After Dinner", dosage: 1.0),
        ];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Register Medication",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Medication name
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Medication Name")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              child: TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Frequency
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Frequency")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: DropdownButton<FrequencyType>(
                value: _freq,
                isExpanded: true,
                dropdownColor: card,
                underline: const SizedBox(),
                iconEnabledColor: Colors.white70,
                items: const [
                  DropdownMenuItem(value: FrequencyType.everyDay, child: Text("EveryDay")),
                  DropdownMenuItem(value: FrequencyType.everyXDays, child: Text("Every X days")),
                  DropdownMenuItem(value: FrequencyType.dayOfWeek, child: Text("Day of the Week")),
                  DropdownMenuItem(value: FrequencyType.dayOfMonth, child: Text("Day of Month")),
                  DropdownMenuItem(value: FrequencyType.xDayEnableDisable, child: Text("X day Enable/X day Disable")),
                  DropdownMenuItem(value: FrequencyType.any, child: Text("Any")),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  _onFrequencyChanged(v);
                },
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _freqSummary(),
                style: const TextStyle(color: Colors.white38, fontSize: 14),
              ),
            ),

            const SizedBox(height: 18),

            // Schedule mode
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Schedule Mode")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: DropdownButton<ScheduleMode>(
                value: _mode,
                isExpanded: true,
                dropdownColor: card,
                underline: const SizedBox(),
                iconEnabledColor: Colors.white70,
                items: const [
                  DropdownMenuItem(value: ScheduleMode.label, child: Text("Label")),
                  DropdownMenuItem(value: ScheduleMode.time, child: Text("Time")),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  _switchScheduleMode(v);
                },
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            Text(_modeExample(), style: const TextStyle(color: Colors.white38, fontSize: 14)),

            const SizedBox(height: 18),

            // Schedule table
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Schedule")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _tableHeader(_mode == ScheduleMode.label ? "Label" : "Time"),
                  const SizedBox(height: 8),
                  ..._scheduleRows.asMap().entries.map((e) {
                    final i = e.key;
                    final r = e.value;
                    return _tableRow(
                      left: r.value,
                      dosage: r.dosage,
                      onEdit: () => _addOrEditSchedule(index: i),
                      onDelete: () => setState(() => _scheduleRows.removeAt(i)),
                    );
                  }),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4DBBFF),
                        foregroundColor: Colors.black,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => _addOrEditSchedule(),
                      icon: const Icon(Icons.add),
                      label: const Text("Add", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Notification Time
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Notification Time")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _timeHeader(),
                  const SizedBox(height: 8),
                  ..._notifyTimes.asMap().entries.map((e) {
                    final i = e.key;
                    final t = e.value;
                    return _timeRow(
                      time: t,
                      onDelete: () => setState(() => _notifyTimes.removeAt(i)),
                    );
                  }),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4DBBFF),
                        foregroundColor: Colors.black,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _addNotificationTime,
                      icon: const Icon(Icons.add),
                      label: const Text("Add", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Notification switch
            Align(alignment: Alignment.centerLeft, child: _sectionTitle("Notification")),
            const SizedBox(height: 10),
            Container(
              decoration: _box(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Text("ON", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Switch(
                    value: _notificationOn,
                    onChanged: (v) => setState(() => _notificationOn = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Save
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4DBBFF),
                  foregroundColor: Colors.black,
                  shape: const StadiumBorder(),
                ),
                onPressed: _save,
                child: const Text("Save", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------- table UI ----------
  Widget _tableHeader(String leftTitle) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Center(
            child: Text(leftTitle,
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          ),
        ),
        Expanded(
          child: Center(
            child: Text("Dosage",
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }

  Widget _tableRow({
    required String left,
    required double dosage,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return InkWell(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: line)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Center(
                child: Text(left, style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  dosage.toStringAsFixed(dosage % 1 == 0 ? 0 : 1),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              color: Colors.white60,
            )
          ],
        ),
      ),
    );
  }

  Widget _timeHeader() {
    return const Row(
      children: [
        Expanded(
          child: Center(
            child: Text("Time", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          ),
        ),
        SizedBox(width: 40),
      ],
    );
  }

  Widget _timeRow({required String time, required VoidCallback onDelete}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Text(time, style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            color: Colors.white60,
          )
        ],
      ),
    );
  }
}
