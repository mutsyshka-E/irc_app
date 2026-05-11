import '../state/current_user.dart';
import '../models/user_role.dart';

bool canCreateSession() {
  final user = currentUser;

  if (user == null) return false;

  return user.role == UserRole.psychologist ||
      user.role == UserRole.speechTherapist;
}