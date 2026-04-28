import 'child.dart';
import 'user_role.dart';

class Session {
  final Child child;
  final DateTime dateTime;
  final String specialist;
  final String notes;
  final UserRole createdBy;

  Session({
    required this.child,
    required this.dateTime,
    required this.specialist,
    this.notes = '',
    required this.createdBy
  });
}