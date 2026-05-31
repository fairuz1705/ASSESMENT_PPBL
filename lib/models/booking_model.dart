class Booking {
  final int? id;
  final String fieldName;
  final String bookingDate;
  final String bookingTime;
  final String sportType;

  Booking({
    this.id,
    required this.fieldName,
    required this.bookingDate,
    required this.bookingTime,
    required this.sportType,
  });

  // Convert Booking object into a Map for SQLite insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'field_name': fieldName,
      'booking_date': bookingDate,
      'booking_time': bookingTime,
      'sport_type': sportType,
    };
  }

  // Extract a Booking object from a Map (retrieved from SQLite)
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      fieldName: map['field_name'],
      bookingDate: map['booking_date'],
      bookingTime: map['booking_time'],
      sportType: map['sport_type'],
    );
  }
}
