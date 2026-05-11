import 'package:flutter/material.dart';
import '../models/child.dart';
import '../services/child_service.dart';
import 'child_profile_screen.dart';
import 'add_children_screen.dart';

class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  final service = ChildService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("База дітей"),
      ),

      body: StreamBuilder<List<Child>>(
        stream: service.getChildren(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final children = snapshot.data!;

          if (children.isEmpty) {
            return const Center(
              child: Text("Немає дітей"),
            );
          }

          return ListView.builder(
            itemCount: children.length,
            itemBuilder: (context, index) {
              final c = children[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChildProfileScreen(child: c),
                      ),
                    );
                  },

                  leading: const Icon(Icons.child_care),

                  title: Text(c.name),

                  subtitle: Text(
                    (c.surname?.isNotEmpty ?? false)
                        ? c.surname!
                        : "Без прізвища",
                  ),
                ),
              );
            },
          );
        },
      ),

      // ➕ FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddChildScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}