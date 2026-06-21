import 'package:your_arena/shared/models/arena_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  IArenaRepository — arena CRUD + status management.
///
///  Firebase implementation: lib/shared/repositories/firebase/firebase_arena_repository.dart
///
///  Courts are embedded in each ArenaModel — no separate court repository needed.
/// ─────────────────────────────────────────────────────────────────────────────

abstract class IArenaRepository {
  // ── Read ──────────────────────────────────────────────────────────────────

  /// Fetch all arenas, optionally filtered by [status] and/or [city].
  Future<List<ArenaModel>> getArenas({
    String? status,
    String? city,
    String? ownerId,
  });

  /// Fetch a single arena by ID. Returns null if not found.
  Future<ArenaModel?> getArena(String arenaId);

  /// Fetch all arenas belonging to a specific owner.
  Future<List<ArenaModel>> getArenasByOwner(String ownerId);

  /// Real-time stream of arenas — used by admin/owner dashboards.
  Stream<List<ArenaModel>> streamArenas({String? status, String? ownerId});

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Create a new arena document. Returns the generated Firestore ID.
  Future<String> createArena(ArenaModel arena);

  /// Overwrite an existing arena document (full update).
  Future<void> updateArena(ArenaModel arena);

  /// Patch only the status and isVerified fields (for admin approve/reject/suspend).
  Future<void> updateArenaStatus(
    String arenaId,
    String status, {
    bool? isVerified,
  });

  /// Set or clear the featured promotion expiry date on an arena.
  /// Pass null to remove the featured flag.
  Future<void> updateFeatured(String arenaId, DateTime? featuredUntil);

  /// Update the discount percent set by admin.
  Future<void> updateDiscount(String arenaId, int discountPercent);
}
