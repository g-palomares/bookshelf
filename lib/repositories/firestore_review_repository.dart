import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review.dart';
import 'review_repository.dart';

class FirestoreReviewRepository implements ReviewRepository {
  FirestoreReviewRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('reviews');

  Review _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
      Review.fromMap(doc.id, doc.data());

  @override
  Future<List<Review>> getReviewsByUser(String userId) async {
    final snap = await _col
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Future<List<Review>> getReviewsByBook(String bookId) async {
    final snap = await _col
        .where('livroId', isEqualTo: bookId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Future<Review> addReview(Review review) async {
    final ref = _col.doc(); // id automático
    await ref.set({
      ...review.toMap(),
      'date': Timestamp.fromDate(review.date),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return review.copyWith(id: ref.id);
  }

  @override
  Future<Review> updateReview(Review review) async {
    // Atualiza só os campos editáveis. O formulário monta o Review sem os
    // campos livro*, e um set completo apagaria esses dados no documento.
    await _col.doc(review.id).update({
      'rating': review.rating,
      'text': review.text,
      'date': Timestamp.fromDate(review.date),
      'relido': review.relido,
      'contemSpoiler': review.contemSpoiler,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return review;
  }

  @override
  Future<void> deleteReview(String id) => _col.doc(id).delete();
}
