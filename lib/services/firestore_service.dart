import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/core/constants/firebase_constants.dart';

/// Thin abstraction over [FirebaseFirestore] for CRUD operations.
///
/// All Firestore reads/writes go through this service so that
/// collection names and common patterns are centralized.
class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  FirebaseFirestore get instance => _firestore;

  // ── Collection References ───────────────────────────────────

  CollectionReference<Map<String, dynamic>> get usersRef =>
      _firestore.collection(FirebaseConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get vehiclesRef =>
      _firestore.collection(FirebaseConstants.vehiclesCollection);

  CollectionReference<Map<String, dynamic>> get routesRef =>
      _firestore.collection(FirebaseConstants.routesCollection);

  CollectionReference<Map<String, dynamic>> get tripsRef =>
      _firestore.collection(FirebaseConstants.tripsCollection);

  CollectionReference<Map<String, dynamic>> get adminQueueRef =>
      _firestore.collection(FirebaseConstants.adminQueueCollection);

  /// Get alerts subcollection for a specific user
  CollectionReference<Map<String, dynamic>> alertsRef(String uid) =>
      usersRef.doc(uid).collection(FirebaseConstants.alertsSubcollection);

  // ── Generic CRUD ────────────────────────────────────────────

  /// Set a document (create or overwrite)
  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) {
    return _firestore.collection(collection).doc(docId).set(
          data,
          merge ? SetOptions(merge: true) : null,
        );
  }

  /// Update specific fields on a document
  Future<void> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collection).doc(docId).update(data);
  }

  /// Get a single document
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
    String collection,
    String docId,
  ) {
    return _firestore.collection(collection).doc(docId).get();
  }

  /// Delete a document
  Future<void> deleteDocument(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).delete();
  }

  /// Stream a single document
  Stream<DocumentSnapshot<Map<String, dynamic>>> documentStream(
    String collection,
    String docId,
  ) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  /// Stream a collection query
  Stream<QuerySnapshot<Map<String, dynamic>>> collectionStream(
    String collection, {
    List<QueryFilter>? filters,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection(collection);

    if (filters != null) {
      for (final f in filters) {
        query = query.where(f.field, isEqualTo: f.isEqualTo, isGreaterThanOrEqualTo: f.isGte, isLessThan: f.isLt);
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots();
  }

  // ── Batch Operations ────────────────────────────────────────

  /// Run a batch write for atomic multi-document operations.
  Future<void> runBatch(void Function(WriteBatch batch) operations) {
    final batch = _firestore.batch();
    operations(batch);
    return batch.commit();
  }

  /// Generate a new document ID without writing
  String generateId(String collection) {
    return _firestore.collection(collection).doc().id;
  }
}

/// Helper class for building query filters
class QueryFilter {
  final String field;
  final Object? isEqualTo;
  final Object? isGte;
  final Object? isLt;

  const QueryFilter({
    required this.field,
    this.isEqualTo,
    this.isGte,
    this.isLt,
  });
}
