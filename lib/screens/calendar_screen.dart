import 'package:flutter/material.dart';
import '../models/session.dart';
import '../services/session_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final service = SessionService();

  DateTime selectedDate = DateTime.now();
  bool monthView = true;

  Color roleColor(String role) {
    switch (role) {
      case "psychologist":
        return Colors.blue;
      case "speechTherapist":
        return Colors.orange;
      case "defectologist":
        return Colors.purple;
      case "rehabilitationSpecialist":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<Session> sessionsForDay(List<Session> sessions, DateTime day) {
    return sessions.where((s) =>
    s.dateTime.year == day.year &&
        s.dateTime.month == day.month &&
        s.dateTime.day == day.day).toList();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final firstDay = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstWeekday = firstDay.weekday;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Календар"),
        actions: [
          IconButton(
            icon: Icon(monthView ? Icons.view_day : Icons.calendar_month),
            onPressed: () {
              setState(() {
                monthView = !monthView;
              });
            },
          ),
        ],
      ),

      body: StreamBuilder<List<Session>>(
        stream: service.getSessions(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final sessions = snapshot.data!;

          // 📅 MONTH VIEW
          if (monthView) {
            return Column(
              children: [

                const SizedBox(height: 10),

                Text(
                  "${now.month}.${now.year}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    Text("Пн"),
                    Text("Вт"),
                    Text("Ср"),
                    Text("Чт"),
                    Text("Пт"),
                    Text("Сб"),
                    Text("Нд"),
                  ],
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                    ),
                    itemCount: daysInMonth + firstWeekday - 1,
                    itemBuilder: (context, index) {
                      if (index < firstWeekday - 1) {
                        return const SizedBox();
                      }

                      final dayNumber = index - firstWeekday + 2;
                      final day = DateTime(now.year, now.month, dayNumber);

                      final daySessions =
                      sessionsForDay(sessions, day);

                      final isSelected =
                          selectedDate.day == day.day &&
                              selectedDate.month == day.month;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedDate = day;
                            monthView = false; // 👉 переход на день
                          });
                        },

                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey),
                            color: isSelected
                                ? Colors.blue.shade100
                                : null,
                          ),

                          child: Stack(
                            children: [

                              Center(child: Text("$dayNumber")),

                              if (daySessions.isNotEmpty)
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: daySessions.take(3).map((s) {
                                        return Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: roleColor(s.createdByRole),
                                            shape: BoxShape.circle,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          // 📋 DAY VIEW
          final daySessions =
          sessionsForDay(sessions, selectedDate);

          return Column(
            children: [

              ListTile(
                title: Text(
                  "${selectedDate.day}.${selectedDate.month}.${selectedDate.year}",
                  style: const TextStyle(fontSize: 18),
                ),
                trailing: TextButton(
                  onPressed: () {
                    setState(() {
                      monthView = true;
                    });
                  },
                  child: const Text("Місяць"),
                ),
              ),

              Expanded(
                child: daySessions.isEmpty
                    ? const Center(child: Text("Немає записів"))
                    : ListView.builder(
                  itemCount: daySessions.length,
                  itemBuilder: (context, index) {
                    final s = daySessions[index];

                    return Card(
                      child: ListTile(
                        leading: Container(
                          width: 10,
                          height: 40,
                          color: roleColor(s.createdByRole),
                        ),
                        title: Text(s.childId),
                        subtitle: Text(
                          "${s.specialist}\n"
                              "${s.dateTime.hour.toString().padLeft(2, '0')}:"
                              "${s.dateTime.minute.toString().padLeft(2, '0')}",
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}