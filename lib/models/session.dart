import 'child.dart';

class Session {
  final String? id;
  final String childId;
  final String specialist;
  final DateTime dateTime;
  final String createdByUid;
  final String createdByRole;
  final String status;

  Session({
    this.id,
    required this.childId,
    required this.specialist,
    required this.dateTime,
    required this.createdByUid,
    required this.createdByRole,
    this.status = "planned",
  });

  Session copyWith({
    String? id,
    String? childId,
    String? specialist,
    DateTime? dateTime,
    String? createdByUid,
    String? createdByRole,
    String? status,
  }) {
    return Session(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      specialist: specialist ?? this.specialist,
      dateTime: dateTime ?? this.dateTime,
      createdByUid: createdByUid ?? this.createdByUid,
      createdByRole: createdByRole ?? this.createdByRole,
      status: status ?? this.status,
    );
  }
}