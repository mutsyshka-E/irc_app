import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../models/user_role.dart';
import '../state/current_user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService authService = AuthService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  UserRole selectedRole = UserRole.psychologist;

  bool isLoading = false;

  Future<void> register() async {
    setState(() => isLoading = true);

    try {
      final cred = await authService.register(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final uid = cred.user!.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'role': selectedRole.name,
      });

      currentUser = CurrentUser(
        uid: uid,
        role: selectedRole,
      );

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Помилка: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Реєстрація")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Ім'я"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Пароль"),
            ),
            const SizedBox(height: 16),

            DropdownButton<UserRole>(
              value: selectedRole,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: UserRole.psychologist,
                  child: Text("Психолог"),
                ),
                DropdownMenuItem(
                  value: UserRole.speechTherapist,
                  child: Text("Логопед"),
                ),
                DropdownMenuItem(
                  value: UserRole.defectologist,
                  child: Text("Дефектолог"),
                ),
                DropdownMenuItem(
                  value: UserRole.rehabilitationSpecialist,
                  child: Text("Реабілітолог"),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedRole = value!);
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : register,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Зареєструватися"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}