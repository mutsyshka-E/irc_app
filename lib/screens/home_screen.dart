import 'package:flutter/material.dart';
import '../models/session.dart';
import '../services/session_service.dart';
import 'add_appointment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SessionService service = SessionService();

  void addSession(Session session) {
    setState(() {
      service.addSession(session);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сьогодні'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: service.sessions.isEmpty
          ? const Center(child: Text('Немає записів'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: service.sessions.length,
        itemBuilder: (context, index) {
          final item = service.sessions[index];

          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(item.child.name),
              subtitle: Text(item.specialist),
              trailing: Text(
                "${item.dateTime.hour}:${item.dateTime.minute.toString().padLeft(2, '0')}",
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C63FF),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddAppointmentScreen(),
            ),
          );

          if (result != null) {
            addSession(result);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}