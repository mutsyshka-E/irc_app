import '../models/user_role.dart';

class CurrentUser {
  final String uid;
  final UserRole role;

  CurrentUser({
    required this.uid,
    required this.role,
  });
}

CurrentUser? currentUser;