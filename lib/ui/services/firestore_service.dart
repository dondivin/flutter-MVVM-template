import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/services/firestore_timeout.dart';
import 'package:template_project/ui/services/logger_service.dart';

class FirestoreService with ListenableServiceMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> streamCollection(String collectionPath) {
    return _firestore.collection(collectionPath).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });
  }

  Future<List<Map<String, dynamic>>> getAll(
    String collectionPath, {
    String? whereField,
    dynamic whereValue,
    String? orderByField,
    bool descending = true,
    int? limit,
  }) async {
    Query query = _firestore.collection(collectionPath);

    if (whereField != null && whereValue != null) {
      query = query.where(whereField, isEqualTo: whereValue);
    }
    if (orderByField != null) {
      query = query.orderBy(orderByField, descending: descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await firestoreRead(query.get(), label: 'getAll.$collectionPath');
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<Map<String, dynamic>?> getById(
      String collectionPath, String docId) async {
    try {
      final snapshot = await firestoreRead(
        _firestore.collection(collectionPath).doc(docId).get(),
        label: 'getById.$collectionPath',
      );
      if (!snapshot.exists) return null;
      return {'id': snapshot.id, ...snapshot.data()!};
    } catch (e) {
      LoggerService.error('Error fetching doc from $collectionPath',
          tag: 'Firestore', error: e);
      return null;
    }
  }

  Future<String?> add(
      String collectionPath, Map<String, dynamic> data) async {
    try {
      final docRef = _firestore.collection(collectionPath).doc();
      final newData = {
        ...data,
        'uid': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await firestoreWrite(docRef.set(newData), label: 'add.$collectionPath');
      return docRef.id;
    } catch (e) {
      LoggerService.error('Error adding doc to $collectionPath',
          tag: 'Firestore', error: e);
      return null;
    }
  }

  Future<bool> update(
    String collectionPath,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await firestoreWrite(
        _firestore.collection(collectionPath).doc(docId).update(data),
        label: 'update.$collectionPath',
      );
      return true;
    } catch (e) {
      LoggerService.error('Error updating doc in $collectionPath',
          tag: 'Firestore', error: e);
      return false;
    }
  }

  Future<bool> delete(String collectionPath, String docId) async {
    try {
      await firestoreWrite(
        _firestore.collection(collectionPath).doc(docId).delete(),
        label: 'delete.$collectionPath',
      );
      return true;
    } catch (e) {
      LoggerService.error('Error deleting doc from $collectionPath',
          tag: 'Firestore', error: e);
      return false;
    }
  }
}
