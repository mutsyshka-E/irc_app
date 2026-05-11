import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:irc_app_mvp/models/user_role.dart';

import '../models/session.dart';
import '../state/current_user.dart';
import '../services/session_service.dart';

class AddAppointmentScreen extends StatefulWidget {
  final Session? sessionToEdit;

  const AddAppointmentScreen({
    super.key,
    this.sessionToEdit,
  });

  @override
  State<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState
    extends State<AddAppointmentScreen> {

  final nameController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  late String specialist;

  final service = SessionService();

  bool get isEdit => widget.sessionToEdit != null;

  @override
  void initState() {
    super.initState();

    final session = widget.sessionToEdit;

    if (session != null) {
      nameController.text = session.childId;
      selectedDate = session.dateTime;
      selectedTime = TimeOfDay.fromDateTime(session.dateTime);
      specialist = session.specialist;
    } else {
      specialist = currentUser?.role.displayName ?? "Unknown";
    }
  }

  Future<void> save() async {
    final user = FirebaseAuth.instance.currentUser;

    if (nameController.text.trim().isEmpty ||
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
      childId: nameController.text.trim(),
      specialist: specialist,
      dateTime: dateTime,
      createdByUid: user.uid,
      createdByRole: currentUser?.role.name ?? "unknown",
      status: widget.sessionToEdit?.status ?? "planned",
    );

    if (isEdit) {
      await service.updateSession(session.id!, session);
    } else {
      await service.addSession(session);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Редагування" : "Новий запис"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "ПІБ дитини",
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () async {
                selectedDate = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  initialDate: selectedDate ?? DateTime.now(),
                );
                setState(() {});
              },
              child: Text(selectedDate == null
                  ? "Обрати дату"
                  : "${selectedDate!.day}.${selectedDate!.month}.${selectedDate!.year}"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () async {
                selectedTime = await showTimePicker(
                  context: context,
                  initialTime: selectedTime ?? TimeOfDay.now(),
                );
                setState(() {});
              },
              child: Text(selectedTime == null
                  ? "Обрати час"
                  : selectedTime!.format(context)),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: save,
              child: Text(isEdit ? "Оновити" : "Зберегти"),
            ),
          ],
        ),
      ),
    );
  }
}