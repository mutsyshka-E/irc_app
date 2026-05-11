import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/session.dart';
import '../models/child.dart';
import '../services/session_service.dart';
import '../services/child_service.dart';
import '../state/current_user.dart';

class AddAppointmentScreen extends StatefulWidget {
  final Session? sessionToEdit;

  const AddAppointmentScreen({super.key, this.sessionToEdit});

  @override
  State<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final sessionService = SessionService();
  final childService = ChildService();

  List<Child> children = [];
  Child? selectedChild;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String status = "planned";

  bool get isEdit => widget.sessionToEdit != null;

  @override
  void initState() {
    super.initState();

    childService.getChildren().listen((data) {
      setState(() {
        children = data;
      });
    });

    final session = widget.sessionToEdit;

    if (session != null) {
      selectedDate = session.dateTime;
      selectedTime = TimeOfDay.fromDateTime(session.dateTime);
      status = session.status;
    }
  }

  Future<void> save() async {
    final user = FirebaseAuth.instance.currentUser;

    if (selectedChild == null ||
        selectedDate == null ||
        selectedTime == null ||
        user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Заповни всі поля")),
      );
      return;
    }

    final dateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    final session = Session(
      id: widget.sessionToEdit?.id,
      childId: selectedChild!.id!,
      specialist: currentUser?.role.name ?? "unknown",
      dateTime: dateTime,
      createdByUid: user.uid,
      createdByRole: currentUser?.role.name ?? "unknown",
      status: status,
    );

    if (isEdit) {
      await sessionService.updateSession(session.id!, session);
    } else {
      await sessionService.addSession(session);
    }

    if (!mounted) return;
    Navigator.pop(context, session);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Редагування запису" : "Новий медичний запис"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 👶 ДИТИНА (пошук-стиль)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonFormField<Child>(
                value: selectedChild,
                items: children.map((child) {
                  return DropdownMenuItem(
                    value: child,
                    child: Text(child.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedChild = value;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Пацієнт (дитина)",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 📅 ДАТА
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              leading: const Icon(Icons.calendar_today),
              title: Text(selectedDate == null
                  ? "Оберіть дату"
                  : "${selectedDate!.day}.${selectedDate!.month}.${selectedDate!.year}"),
              onTap: () async {
                selectedDate = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  initialDate: selectedDate ?? DateTime.now(),
                );
                setState(() {});
              },
            ),

            const SizedBox(height: 10),

            // ⏰ ЧАС
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              leading: const Icon(Icons.access_time),
              title: Text(selectedTime == null
                  ? "Оберіть час"
                  : selectedTime!.format(context)),
              onTap: () async {
                selectedTime = await showTimePicker(
                  context: context,
                  initialTime: selectedTime ?? TimeOfDay.now(),
                );
                setState(() {});
              },
            ),

            const SizedBox(height: 16),

            // 📌 СТАТУС
            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(
                  value: "planned",
                  child: Text("Заплановано"),
                ),
                DropdownMenuItem(
                  value: "done",
                  child: Text("Виконано"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  status = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Статус",
              ),
            ),

            const Spacer(),

            // 💾 КНОПКА
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: save,
                child: Text(isEdit ? "Оновити запис" : "Створити запис"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}