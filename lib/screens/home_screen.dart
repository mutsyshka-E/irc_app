import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/session.dart';
import '../models/child.dart';
import '../services/session_service.dart';
import '../services/child_service.dart';

import '../state/current_user.dart';

import 'add_appointment_screen.dart';
import 'calendar_screen.dart';
import 'children_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 1;

  final sessionService = SessionService();
  final childService = ChildService();

  List<Child> children = [];

  bool showOnlyMine = true;

  @override
  void initState() {
    super.initState();

    childService.getChildren().listen((data) {
      setState(() {
        children = data;
      });
    });
  }

  String getChildName(String childId) {
    final child = children.firstWhere(
          (c) => c.id == childId,
      orElse: () => Child(
        id: '',
        name: 'Невідомо',
      ),
    );

    return child.name;
  }

  Widget buildSessions() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("Користувач не авторизований"));
    }

    final role = currentUser?.role.name ?? "unknown";

    return StreamBuilder<List<Session>>(
      stream: sessionService.getSessions(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final sessions = snapshot.data!;

        final filtered = sessions.where((s) {
          final isMine = s.createdByUid == user.uid;

          if (role == "admin") {
            return showOnlyMine ? isMine : true;
          }

          return isMine;
        }).toList();

        if (filtered.isEmpty) {
          return const Center(child: Text("Немає записів"));
        }

        return ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final s = filtered[index];

            return Card(
              child: ListTile(
                title: Text(getChildName(s.childId)),
                subtitle: Text(
                  "${s.specialist}\n"
                      "${s.dateTime.hour.toString().padLeft(2, '0')}:"
                      "${s.dateTime.minute.toString().padLeft(2, '0')}\n"
                      "${s.status}",
                ),
                leading: Icon(
                  s.status == "done"
                      ? Icons.check_circle
                      : Icons.schedule,
                  color:
                  s.status == "done" ? Colors.green : Colors.orange,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    sessionService.deleteSession(s.id!);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChildrenScreen(),
      buildSessions(),
      const CalendarScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Система записів"),
      ),

      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.child_care),
            label: "Діти",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Записи",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Календар",
          ),
        ],
      ),

      floatingActionButton: currentIndex == 1
          ? FloatingActionButton(
        onPressed: () async {
          final newSession = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddAppointmentScreen(),
            ),
          );

          if (newSession != null) {
            await sessionService.addSession(newSession);
          }
        },
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}