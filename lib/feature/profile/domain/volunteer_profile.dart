class VolunteerProfile {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String dniDocument;
  final String universityName;
  final String studentCode;
  final String phoneNumber;
  final int accumulatedHours;
  final List<String> causes;
  final String availability;
  final String preferredModality;

  const VolunteerProfile({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.dniDocument,
    required this.universityName,
    required this.studentCode,
    required this.phoneNumber,
    required this.accumulatedHours,
    required this.causes,
    required this.availability,
    required this.preferredModality,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory VolunteerProfile.fromJson(Map<String, dynamic> json) {
    final prefs = json['preferences'] as Map<String, dynamic>?;
    final causesRaw = prefs?['causes'] as List<dynamic>? ?? const [];

    return VolunteerProfile(
      id: (json['id'] as num?)?.toInt() ?? 1,
      userId: (json['userId'] as num?)?.toInt() ?? 1,
      firstName: json['firstName']?.toString() ?? 'Volunteer',
      lastName: json['lastName']?.toString() ?? 'BlockV',
      dniDocument: json['dniDocument']?.toString() ?? '71234567',
      universityName: json['universityName']?.toString() ?? 'UPC',
      studentCode: json['studentCode']?.toString() ?? 'U202210001',
      phoneNumber: json['phoneNumber']?.toString() ?? '999888777',
      accumulatedHours: (json['accumulatedHours'] as num?)?.toInt() ?? 0,
      causes: causesRaw.map((e) => e.toString()).toList(),
      availability: prefs?['availability']?.toString() ?? 'Weekends',
      preferredModality: prefs?['preferredModality']?.toString() ?? 'In person',
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'dni_document': dniDocument,
      'university_name': universityName,
      'student_code': studentCode,
      'phone_number': phoneNumber,
      'accumulated_hours': accumulatedHours,
      'causes_csv': causes.join('|'),
      'availability': availability,
      'preferred_modality': preferredModality,
    };
  }

  factory VolunteerProfile.fromDbMap(Map<String, dynamic> map) {
    final csv = map['causes_csv']?.toString() ?? '';
    return VolunteerProfile(
      id: (map['id'] as num?)?.toInt() ?? 1,
      userId: (map['user_id'] as num?)?.toInt() ?? 1,
      firstName: map['first_name']?.toString() ?? 'Volunteer',
      lastName: map['last_name']?.toString() ?? 'BlockV',
      dniDocument: map['dni_document']?.toString() ?? '',
      universityName: map['university_name']?.toString() ?? 'UPC',
      studentCode: map['student_code']?.toString() ?? '',
      phoneNumber: map['phone_number']?.toString() ?? '',
      accumulatedHours: (map['accumulated_hours'] as num?)?.toInt() ?? 0,
      causes: csv.isEmpty
          ? const []
          : csv.split('|').where((e) => e.trim().isNotEmpty).toList(),
      availability: map['availability']?.toString() ?? 'Weekends',
      preferredModality: map['preferred_modality']?.toString() ?? 'In person',
    );
  }
}
