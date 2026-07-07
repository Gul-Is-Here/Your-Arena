import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/shared/models/featured_request_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_featured_repository.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseFeaturedRepository — Firestore implementation of IFeaturedRepository.
///
///  Firestore collection: featuredRequests
///
///  No composite indexes needed — single-field filters only, sorted in Dart.
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseFeaturedRepository implements IFeaturedRepository {
  FirebaseFeaturedRepository()
      : _col = FirebaseFirestore.instance.collection('featuredRequests');

  final CollectionReference<Map<String, dynamic>> _col;

  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<List<FeaturedRequestModel>> getAllRequests({String? status}) async {
    Query<Map<String, dynamic>> q = _col;
    if (status != null) q = q.where('status', isEqualTo: status);
    final snap = await q.get();
    return snap.docs
        .map((d) => FeaturedRequestModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
        .toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  }

  @override
  Future<List<FeaturedRequestModel>> getRequestsByOwner(String ownerId) async {
    final snap =
        await _col.where('ownerId', isEqualTo: ownerId).get();
    return snap.docs
        .map((d) => FeaturedRequestModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
        .toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  }

  @override
  Future<FeaturedRequestModel?> getRequest(String requestId) async {
    final doc = await _col.doc(requestId).get();
    if (!doc.exists) return null;
    return FeaturedRequestModel.fromFirestore(
        doc as DocumentSnapshot<Map<String, dynamic>>);
  }

  @override
  Stream<int> streamPendingCount() => _col
      .where('status', isEqualTo: 'payment_submitted')
      .snapshots()
      .map((snap) => snap.size);

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<String> createRequest(FeaturedRequestModel request) async {
    final ref = await _col.add(request.toFirestore());
    return ref.id;
  }

  @override
  Future<void> submitPaymentScreenshot(
          String requestId, String screenshotUrl) =>
      _col.doc(requestId).update({
        'paymentScreenshotUrl': screenshotUrl,
        'status': 'payment_submitted',
      });

  @override
  Future<void> approveRequest(
    String requestId, {
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      _col.doc(requestId).update({
        'status': 'active',
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
      });

  @override
  Future<void> rejectRequest(String requestId, String reason) =>
      _col.doc(requestId).update({
        'status': 'rejected',
        'rejectionReason': reason,
      });
}
