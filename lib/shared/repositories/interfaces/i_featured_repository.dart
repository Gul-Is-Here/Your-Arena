import 'package:your_arena/shared/models/featured_request_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  IFeaturedRepository — featured arena request lifecycle.
///
///  Firebase implementation: lib/shared/repositories/firebase/firebase_featured_repository.dart
///
///  Flow:
///    Owner submits  →  pending_payment
///    Owner pays & uploads screenshot  →  payment_submitted
///    Admin approves  →  active  (also updates arena.featuredUntil)
///    Admin rejects  →  rejected
///    endDate passes  →  expired  (client-side check, or Cloud Function)
/// ─────────────────────────────────────────────────────────────────────────────

abstract class IFeaturedRepository {
  // ── Read ──────────────────────────────────────────────────────────────────

  /// All requests platform-wide. Admin use.
  Future<List<FeaturedRequestModel>> getAllRequests({String? status});

  /// All requests submitted by a specific owner.
  Future<List<FeaturedRequestModel>> getRequestsByOwner(String ownerId);

  /// Single request by ID.
  Future<FeaturedRequestModel?> getRequest(String requestId);

  /// Real-time stream of pending_review requests — for admin dashboard badge.
  Stream<int> streamPendingCount();

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Create a new featured request. Returns the Firestore document ID.
  Future<String> createRequest(FeaturedRequestModel request);

  /// Attach a payment screenshot URL after the owner uploads the image.
  Future<void> submitPaymentScreenshot(String requestId, String screenshotUrl);

  /// Admin approves: sets status=active, startDate, endDate.
  /// The caller is also responsible for calling IArenaRepository.updateFeatured.
  Future<void> approveRequest(
    String requestId, {
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Admin rejects: sets status=rejected and stores the reason.
  Future<void> rejectRequest(String requestId, String reason);
}
