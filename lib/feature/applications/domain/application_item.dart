class ApplicationItem {
  final int id;
  final int convocatoriaId;
  final int volunteerId;
  final String convocatoriaTitle;
  final String organizationName;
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
    required this.status,
    required this.motivation,
    this.rejectionReason,
    required this.appliedAt,
  });

  factory ApplicationItem.fromJson(Map<String, dynamic> json) {
    return ApplicationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      convocatoriaId: (json['convocatoriaId'] as num?)?.toInt() ?? 0,
      volunteerId: (json['volunteerId'] as num?)?.toInt() ?? 0,
      convocatoriaTitle: json['convocatoriaTitle']?.toString() ??
          'Volunteering #${json['convocatoriaId'] ?? ''}',
      organizationName:
          json['organizationName']?.toString() ?? 'BlockVoluntariado Partner',
      status: json['status']?.toString() ?? 'PENDIENTE',
      motivation: json['motivationMessage']?.toString() ??
          json['motivation']?.toString() ??
          '',
      rejectionReason: json['rejectionReason']?.toString(),
      appliedAt: json['createdAt']?.toString() ??
          json['appliedAt']?.toString() ??
          '2026-11-18',
    );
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
