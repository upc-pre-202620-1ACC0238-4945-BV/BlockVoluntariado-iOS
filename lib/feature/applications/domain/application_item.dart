class ApplicationItem {
  final int id;
  final int convocatoriaId;
  final int volunteerId;
  final String convocatoriaTitle;
  final String organizationName;
  final String? volunteerName;
  final String? volunteerUsername;
  final String status;
  final String motivation;
  final String? rejectionReason;
  final String appliedAt;

  const ApplicationItem({
    required this.id,
    required this.convocatoriaId,
    this.volunteerId = 0,
    required this.convocatoriaTitle,
    required this.organizationName,
    this.volunteerName,
    this.volunteerUsername,
    required this.status,
    required this.motivation,
    this.rejectionReason,
    required this.appliedAt,
  });

  String get displayVolunteerTitle {
    final name = volunteerName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final username = volunteerUsername?.trim() ?? '';
    if (username.isNotEmpty) return username;
    return 'Voluntario #$volunteerId';
  }

  factory ApplicationItem.fromJson(Map<String, dynamic> json) {
    final convId = (json['convocatoriaId'] as num?)?.toInt() ?? 0;
    final rawTitle = json['convocatoriaTitle']?.toString().trim() ?? '';
    final rawOrg = json['organizationName']?.toString().trim() ?? '';
    final rawApplied = json['createdAt']?.toString() ??
        json['appliedAt']?.toString() ??
        '2026-11-18';
    final appliedDate =
        rawApplied.length >= 10 ? rawApplied.substring(0, 10) : rawApplied;

    return ApplicationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      convocatoriaId: convId,
      volunteerId: (json['volunteerId'] as num?)?.toInt() ?? 0,
      convocatoriaTitle:
          rawTitle.isNotEmpty ? rawTitle : 'Voluntariado #$convId',
      organizationName: rawOrg.isNotEmpty ? rawOrg : 'Organización Aliada',
      volunteerName: _nonBlankOrNull(json['volunteerName']?.toString()),
      volunteerUsername: _nonBlankOrNull(json['volunteerUsername']?.toString()),
      status: json['status']?.toString() ?? 'PENDIENTE',
      motivation: json['motivationMessage']?.toString() ??
          json['motivation']?.toString() ??
          '',
      rejectionReason: json['rejectionReason']?.toString(),
      appliedAt: appliedDate,
    );
  }

  static String? _nonBlankOrNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'convocatoria_id': convocatoriaId,
      'convocatoria_title': convocatoriaTitle,
      'organization_name': organizationName,
      'status': status,
      'motivation': motivation,
      'applied_at': appliedAt,
    };
  }

  factory ApplicationItem.fromDbMap(Map<String, dynamic> map) {
    return ApplicationItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      convocatoriaId: (map['convocatoria_id'] as num?)?.toInt() ?? 0,
      convocatoriaTitle: map['convocatoria_title']?.toString() ?? '',
      organizationName: map['organization_name']?.toString() ?? '',
      status: map['status']?.toString() ?? 'PENDIENTE',
      motivation: map['motivation']?.toString() ?? '',
      appliedAt: map['applied_at']?.toString() ?? '',
    );
  }
}
