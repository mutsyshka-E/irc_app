import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child.dart';

class ChildService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addChild(Child child) async {
    await _db.collection('children').add({
      'name': child.name,
      'surname': child.surname ?? '',
      'parentPhone': child.parentPhone ?? '',
      'notes': child.notes ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Child>> getChildren() {
    return _db
        .collection('children')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return Child(
          id: doc.id,
          name: data['name'] ?? '',
          surname: data['surname'] ?? '',
          parentPhone: data['parentPhone'] ?? '',
          notes: data['notes'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> deleteChild(String id) async {
    await _db.collection('children').doc(id).delete();
  }
}