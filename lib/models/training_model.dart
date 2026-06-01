class PersonalTraining {
  final int? id;
  final String title;
  final String sportType;
  final String date;
  final String time;
  final String description;
  final bool isCompleted;
  final String? notes;

  PersonalTraining({
    this.id,
    required this.title,
    required this.sportType,
    required this.date,
    required this.time,
    required this.description,
    this.isCompleted = false,
    this.notes,
  });

  // Convert PersonalTraining object into a Map for SQLite insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'sport_type': sportType,
      'date': date,
      'time': time,
      'description': description,
      'is_completed': isCompleted ? 1 : 0,
      'notes': notes,
    };
  }

  // Extract a PersonalTraining object from a Map
  factory PersonalTraining.fromMap(Map<String, dynamic> map) {
    return PersonalTraining(
      id: map['id'],
      title: map['title'],
      sportType: map['sport_type'],
      date: map['date'],
      time: map['time'],
      description: map['description'] ?? '',
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      notes: map['notes'],
    );
  }
}
