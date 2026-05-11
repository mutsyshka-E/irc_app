import 'package:flutter/material.dart';
import '../models/child.dart';
import '../services/child_service.dart';

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final phoneController = TextEditingController();
  final notesController = TextEditingController();

  final service = ChildService();

  bool isLoading = false;

  Future<void> save() async {
    final name = nameController.text.trim();
    final surname = surnameController.text.trim();
    final phone = phoneController.text.trim();
    final notes = notesController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Введи імʼя дитини")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await service.addChild(
        Child(
          name: name,
          surname: surname,
          parentPhone: phone,
          notes: notes,
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Дитину додано ✅")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Помилка: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    surnameController.dispose();
    phoneController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Додати дитину"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Імʼя"),
            ),

            TextField(
              controller: surnameController,
              decoration: const InputDecoration(labelText: "Прізвище"),
            ),

            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: "Телефон батьків"),
              keyboardType: TextInputType.phone,
            ),

            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: "Нотатки"),
              maxLines: 3,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : save,
                child: isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text("Зберегти"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}