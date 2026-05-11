import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/session.dart';
import '../services/session_service.dart';

class ChildProfileScreen extends StatelessWidget {
  final Child child;

  ChildProfileScreen({
    super.key,
    required this.child,
  });

  final sessionService = SessionService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(child.name),
        centerTitle: true,
      ),

      body: StreamBuilder<List<Session>>(
        stream: sessionService.getSessions(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final sessions = snapshot.data!
              .where((s) => s.childId == child.id)
              .toList();

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 👶 INFO CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade100,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Інформація про дитину",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text("Імʼя: ${child.name}"),
                        Text("Прізвище: ${child.surname ?? '-'}"),
                        Text("Телефон батьків: ${child.parentPhone ?? '-'}"),
                        Text("Нотатки: ${child.notes ?? '-'}"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📋 HISTORY TITLE
                  const Text(
                    "Історія записів",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 📅 SESSIONS
                  if (sessions.isEmpty)
                    const Text("Немає записів"),

                  ...sessions.map((s) {
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          s.status == "done"
                              ? Icons.check_circle
                              : Icons.schedule,
                          color: s.status == "done"
                              ? Colors.green
                              : Colors.orange,
                        ),
                        title: Text(
                          "${s.dateTime.day}.${s.dateTime.month}.${s.dateTime.year}",
                        ),
                        subtitle: Text(
                          "${s.specialist}\n${s.status}",
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}