import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/session.dart';

class SessionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addSession(Session session) async {
    await _db.collection('sessions').add({
      'childId': session.childId,
      'specialist': session.specialist,
      'dateTime': Timestamp.fromDate(session.dateTime),
      'createdByUid': session.createdByUid,
      'createdByRole': session.createdByRole,
      'status': session.status,
    });
  }

  Future<void> updateSession(String id, Session session) async {
    await _db.collection('sessions').doc(id).update({
      'childId': session.childId,
      'specialist': session.specialist,
      'dateTime': Timestamp.fromDate(session.dateTime),
      'createdByUid': session.createdByUid,
      'createdByRole': session.createdByRole,
      'status': session.status,
    });
  }

  Stream<List<Session>> getSessions() {
    return _db.collection('sessions').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return Session(
          id: doc.id,
          childId: data['childId'] ?? '',
          specialist: data['specialist'] ?? '',
          dateTime: (data['dateTime'] as Timestamp).toDate(),
          createdByUid: data['createdByUid'] ?? '',
          createdByRole: data['createdByRole'] ?? '',
          status: data['status'] ?? 'planned',
        );
      }).toList();
    });
  }

  Future<void> deleteSession(String id) async {
    await _db.collection('sessions').doc(id).delete();
  }

  Future<void> markAsDone(String id) async {
    await _db.collection('sessions').doc(id).update({
      'status': 'done',
    });
  }
}