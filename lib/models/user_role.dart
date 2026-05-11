enum UserRole {
  psychologist,
  speechTherapist,
  defectologist,
  rehabilitationSpecialist,
}

extension UserRoleExt on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.psychologist:
        return "Психолог";
      case UserRole.speechTherapist:
        return "Логопед";
      case UserRole.defectologist:
        return "Дефектолог";
      case UserRole.rehabilitationSpecialist:
        return "Реабілітолог";
    }
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
          (e) => e.name == value,
      orElse: () => UserRole.psychologist,
    );
  }
}