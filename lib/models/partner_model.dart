class PartnerRequest {
  final int? id;
  final String creatorName;
  final String sportType;
  final String matchDate;
  final String matchTime;
  final String venue;
  final int slotsNeeded;
  final double distanceKm;

  PartnerRequest({
    this.id,
    required this.creatorName,
    required this.sportType,
    required this.matchDate,
    required this.matchTime,
    required this.venue,
    required this.slotsNeeded,
    this.distanceKm = 0.0,
  });

  // Convert PartnerRequest object into a Map for SQLite insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'creator_name': creatorName,
      'sport_type': sportType,
      'match_date': matchDate,
      'match_time': matchTime,
      'venue': venue,
      'slots_needed': slotsNeeded,
      'distance_km': distanceKm,
    };
  }

  // Extract a PartnerRequest object from a Map
  factory PartnerRequest.fromMap(Map<String, dynamic> map) {
    return PartnerRequest(
      id: map['id'],
      creatorName: map['creator_name'],
      sportType: map['sport_type'],
      matchDate: map['match_date'],
      matchTime: map['match_time'],
      venue: map['venue'],
      slotsNeeded: map['slots_needed'],
      distanceKm: (map['distance_km'] as num? ?? 0.0).toDouble(),
    );
  }
}

