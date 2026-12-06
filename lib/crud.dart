import 'package:cloud_firestore/cloud_firestore.dart';

class CrudService {
  CrudService(String collectionName, {FirebaseFirestore? firestore})
    : _collectionName = collectionName.trim(),
      _firestore = firestore ?? FirebaseFirestore.instance {
    if (_collectionName.isEmpty) {
      throw ArgumentError.value(collectionName, 'collectionName');
    }
  }

  final String _collectionName;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(_collectionName);

  Future<String> create(Map<String, dynamic> data, {String? documentId}) async {
    final reference = documentId == null
        ? _collection.doc()
        : _collection.doc(_validateDocumentId(documentId));
    await reference.set(data);
    return reference.id;
  }

  Future<Map<String, dynamic>?> read(String documentId) async {
    final snapshot = await _collection
        .doc(_validateDocumentId(documentId))
        .get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return {...data, 'id': snapshot.id};
  }

  Future<List<Map<String, dynamic>>> readAll() async {
    final snapshot = await _collection.get();
    return snapshot.docs
        .map((document) => {...document.data(), 'id': document.id})
        .toList(growable: false);
  }

  Stream<List<Map<String, dynamic>>> watchAll() {
    return _collection.snapshots().map(
      (snapshot) => snapshot.docs
          .map((document) => {...document.data(), 'id': document.id})
          .toList(growable: false),
    );
  }

  Future<void> update(String documentId, Map<String, dynamic> data) async {
    await _collection.doc(_validateDocumentId(documentId)).update(data);
  }

  Future<void> upsert(String documentId, Map<String, dynamic> data) async {
    await _collection
        .doc(_validateDocumentId(documentId))
        .set(data, SetOptions(merge: true));
  }

  Future<void> delete(String documentId) async {
    await _collection.doc(_validateDocumentId(documentId)).delete();
  }

  String _validateDocumentId(String documentId) {
    final id = documentId.trim();
    if (id.isEmpty) {
      throw ArgumentError.value(documentId, 'documentId');
    }
    return id;
  }
}
