class EventModel {
  final int id;
  final String title;
  final String description;
  final String eventType;
  final String startDate;
  final String endDate;
  final String checkinStart;
  final String checkinEnd;
  final int graceTime;
  final double latitude;
  final double longitude;
  final double radius;
  final int minAttendanceDays;
  final int maxParticipants;
  final String verificationMode;
  final String? dynamicCode;
  final String? organizerName;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.eventType,
    required this.startDate,
    required this.endDate,
    required this.checkinStart,
    required this.checkinEnd,
    this.graceTime = 5,
    required this.latitude,
    required this.longitude,
    required this.radius,
    this.minAttendanceDays = 1,
    this.maxParticipants = 100,
    this.verificationMode = 'BOTH',
    this.dynamicCode,
    this.organizerName,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      eventType: json['event_type'] ?? 'WORKSHOP',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      checkinStart: json['checkin_start'] ?? '',
      checkinEnd: json['checkin_end'] ?? '',
      graceTime: json['grace_time'] ?? 5,
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      radius: (json['radius'] ?? 0).toDouble(),
      minAttendanceDays: json['min_attendance_days'] ?? 1,
      maxParticipants: json['max_participants'] ?? 100,
      verificationMode: json['verification_mode'] ?? 'BOTH',
      dynamicCode: json['dynamic_code'],
      organizerName: json['organizer_name'],
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'event_type': eventType,
    'start_date': startDate,
    'end_date': endDate,
    'checkin_start': checkinStart,
    'checkin_end': checkinEnd,
    'grace_time': graceTime,
    'latitude': latitude,
    'longitude': longitude,
    'radius': radius,
    'min_attendance_days': minAttendanceDays,
    'max_participants': maxParticipants,
    'verification_mode': verificationMode,
  };

  bool get isInternship => eventType == 'INTERNSHIP';
}
