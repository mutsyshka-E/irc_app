import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_role.dart';
import '../state/current_user.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  Future<void> loadCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await _db.collection("users").doc(user.uid).get();

    final data = doc.data();
    if (data == null) return;

    final roleString = data['role'] ?? "psychologist";

    currentUser = CurrentUser(
      uid: user.uid,
      role: UserRole.values.firstWhere(
            (e) => e.name == roleString,
        orElse: () => UserRole.psychologist,
      ),
    );
  }
}