import 'package:flutter/material.dart';
import '../models/session.dart';
import '../models/child.dart';
import '../state/current_user.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key});

  @override
  State<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final nameController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String specialist = "Логопед";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Новий запис")),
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
                  initialDate: DateTime.now(),
                );
                setState(() {});
              },
              child: Text(
                selectedDate == null
                    ? "Обрати дату"
                    : "${selectedDate!.day}.${selectedDate!.month}.${selectedDate!.year}",
              ),
            ),

            ElevatedButton(
              onPressed: () async {
                selectedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                setState(() {});
              },
              child: Text(
                selectedTime == null
                    ? "Обрати час"
                    : selectedTime!.format(context),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButton<String>(
              value: specialist,
              items: const [
                "Логопед",
                "Психолог",
                "Дефектолог",
                "Реабілітолог",
              ]
                  .map(
                    (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ),
              )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  specialist = value!;
                });
              },
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    selectedDate == null ||
                    selectedTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Заповни всі поля"),
                    ),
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
                  child: Child(
                    name: nameController.text,
                    age: 5,
                  ),
                  dateTime: dateTime,
                  specialist: specialist,
                  createdBy: currentUser.role, // 🔥 ВАЖЛИВО
                );

                Navigator.pop(context, session);
              },
              child: const Text("Зберегти"),
            ),
          ],
        ),
      ),
    );
  }
}