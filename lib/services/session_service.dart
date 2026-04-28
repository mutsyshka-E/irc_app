import '../models/session.dart';

class SessionService {
  List<Session> sessions = [];

  void addSession(Session session) {
    sessions.add(session);
  }

  bool isTimeTaken(DateTime time) {
    return sessions.any((s) =>
    s.dateTime.year == time.year &&
        s.dateTime.month == time.month &&
        s.dateTime.day == time.day &&
        s.dateTime.hour == time.hour
    );
  }
}