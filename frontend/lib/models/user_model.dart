class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final bool isStaff;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.isStaff = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'REGISTRANT',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      isStaff: json['is_staff'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'role': role,
    'first_name': firstName,
    'last_name': lastName,
    'is_staff': isStaff,
  };

  bool get isOrganizer => role == 'ORGANIZER';
  bool get isRegistrant => role == 'REGISTRANT';
  String get fullName => '$firstName $lastName'.trim().isEmpty ? username : '$firstName $lastName'.trim();
}
