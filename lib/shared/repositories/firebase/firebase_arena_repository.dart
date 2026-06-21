import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  FirebaseArenaRepository — Firestore implementation of IArenaRepository.
///
///  Firestore collection: arenas
///
///  Courts are stored as an embedded array — no subcollection needed.
///  Index requirements:
///    • arenas: status ASC, createdAt DESC  (for getArenas with status filter)
///    • arenas: ownerId ASC, createdAt DESC (for getArenasByOwner)
/// ─────────────────────────────────────────────────────────────────────────────

class FirebaseArenaRepository implements IArenaRepository {
  FirebaseArenaRepository() : _col = FirebaseFirestore.instance.collection('arenas');

  final CollectionReference<Map<String, dynamic>> _col;

  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<List<ArenaModel>> getArenas({
    String? status,
    String? city,
    String? ownerId,
  }) async {
    // Filter in Firestore, sort in Dart — avoids composite index requirements.
    Query<Map<String, dynamic>> q = _col;

    if (status != null)  q = q.where('status',  isEqualTo: status);
    if (city != null)    q = q.where('city',    isEqualTo: city);
    if (ownerId != null) q = q.where('ownerId', isEqualTo: ownerId);

    final snap = await q.get();
    final list = snap.docs
        .map((d) => ArenaModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<ArenaModel?> getArena(String arenaId) async {
    final doc = await _col.doc(arenaId).get();
    if (!doc.exists) return null;
    return ArenaModel.fromFirestore(
        doc as DocumentSnapshot<Map<String, dynamic>>);
  }

  @override
  Future<List<ArenaModel>> getArenasByOwner(String ownerId) async {
    // No orderBy — sort in Dart to avoid requiring a composite index.
    final snap = await _col
        .where('ownerId', isEqualTo: ownerId)
        .get();
    final list = snap.docs
        .map((d) => ArenaModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Stream<List<ArenaModel>> streamArenas({String? status, String? ownerId}) {
    Query<Map<String, dynamic>> q = _col;

    if (status  != null) q = q.where('status',  isEqualTo: status);
    if (ownerId != null) q = q.where('ownerId', isEqualTo: ownerId);

    return q.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => ArenaModel.fromFirestore(
                d as DocumentSnapshot<Map<String, dynamic>>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<String> createArena(ArenaModel arena) async {
    final ref = await _col.add(arena.toFirestore());
    return ref.id;
  }

  @override
  Future<void> updateArena(ArenaModel arena) =>
      _col.doc(arena.id).set(arena.toFirestore());

  @override
  Future<void> updateArenaStatus(
    String arenaId,
    String status, {
    bool? isVerified,
  }) {
    final data = <String, dynamic>{'status': status};
    if (isVerified != null) data['isVerified'] = isVerified;
    return _col.doc(arenaId).update(data);
  }

  @override
  Future<void> updateFeatured(String arenaId, DateTime? featuredUntil) =>
      _col.doc(arenaId).update({
        'featuredUntil': featuredUntil != null
            ? Timestamp.fromDate(featuredUntil)
            : null,
      });

  @override
  Future<void> updateDiscount(String arenaId, int discountPercent) =>
      _col.doc(arenaId).update({'discountPercent': discountPercent});
}
