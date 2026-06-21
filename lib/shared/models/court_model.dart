/// ─────────────────────────────────────────────────────────────────────────────
///  CourtModel — a single court inside an arena.
///
///  Stored as an embedded array inside ArenaModel, NOT a subcollection.
///  This avoids an extra Firestore read when listing arenas.
///
///  Firestore path: arenas/{arenaId}  →  courts: [ {...}, {...} ]
/// ─────────────────────────────────────────────────────────────────────────────

class CourtModel {
  const CourtModel({
    required this.id,
    required this.name,
    required this.sport,
    required this.pricePerHour,
    required this.capacity,
    required this.surface,
    this.isIndoor = false,
    this.dimensions = '',
    this.courtFeatures = const [],
  });

  final String id;

  /// Display name — e.g. "Cricket Net 1", "Padel Court A"
  final String name;

  /// Sport type — e.g. "Cricket", "Football", "Padel", "Badminton"
  final String sport;

  final double pricePerHour;

  /// Max players at once
  final int capacity;

  /// "Grass" | "Artificial Turf" | "Hardwood" | "Concrete" | "Clay"
  final String surface;

  final bool isIndoor;

  /// e.g. "90m × 60m" — empty if unknown
  final String dimensions;

  /// e.g. ["Floodlights", "AC", "Ball Provided", "Coaching"]
  final List<String> courtFeatures;

  // ── Computed ──────────────────────────────────────────────────────────────

  /// Advance amount = 40% of hourly rate (shown at booking)
  double get advanceAmount => pricePerHour * 0.40;

  // ── Serialisation ─────────────────────────────────────────────────────────

  factory CourtModel.fromMap(Map<String, dynamic> map) => CourtModel(
        id:            map['id']            as String? ?? '',
        name:          map['name']          as String? ?? '',
        sport:         map['sport']         as String? ?? '',
        pricePerHour:  (map['pricePerHour'] as num).toDouble(),
        capacity:      (map['capacity']     as num).toInt(),
        surface:       map['surface']       as String? ?? '',
        isIndoor:      map['isIndoor']      as bool?   ?? false,
        dimensions:    map['dimensions']    as String? ?? '',
        courtFeatures: List<String>.from(map['courtFeatures'] as List? ?? []),
      );

  Map<String, dynamic> toMap() => {
        'id':            id,
        'name':          name,
        'sport':         sport,
        'pricePerHour':  pricePerHour,
        'capacity':      capacity,
        'surface':       surface,
        'isIndoor':      isIndoor,
        'dimensions':    dimensions,
        'courtFeatures': courtFeatures,
      };

  // ── copyWith ──────────────────────────────────────────────────────────────

  CourtModel copyWith({
    String? id,
    String? name,
    String? sport,
    double? pricePerHour,
    int? capacity,
    String? surface,
    bool? isIndoor,
    String? dimensions,
    List<String>? courtFeatures,
  }) =>
      CourtModel(
        id:            id            ?? this.id,
        name:          name          ?? this.name,
        sport:         sport         ?? this.sport,
        pricePerHour:  pricePerHour  ?? this.pricePerHour,
        capacity:      capacity      ?? this.capacity,
        surface:       surface       ?? this.surface,
        isIndoor:      isIndoor      ?? this.isIndoor,
        dimensions:    dimensions    ?? this.dimensions,
        courtFeatures: courtFeatures ?? this.courtFeatures,
      );

  @override
  String toString() => 'CourtModel(id: $id, name: $name, sport: $sport)';
}
