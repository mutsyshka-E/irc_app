import '../models/session.dart';

class SessionGrouping {
  static Map<String, List<Session>> groupByDate(List<Session> sessions) {
    final Map<String, List<Session>> map = {};

    for (final session in sessions) {
      final date = session.dateTime;

      final key = "${date.year}-${date.month}-${date.day}";

      if (!map.containsKey(key)) {
        map[key] = [];
      }

      map[key]!.add(session);
    }

    return map;
  }
}