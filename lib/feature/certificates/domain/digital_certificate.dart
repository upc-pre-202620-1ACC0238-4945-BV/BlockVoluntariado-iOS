class DigitalCertificate {
  final int id;
  final int volunteerId;
  final int convocatoriaId;
  final int? organizationId;
  final String verificationHash;
  final String? issuerSignature;
  final bool integrityVerified;
  final String verificationMethod;
  final int accreditedHours;
  final String? pdfDownloadUrl;
  final String issuedAt;
  final String convocatoriaTitle;
  final String organizationName;
  final String? volunteerName;
  final String? district;
  final String? addressLine;
  final String? startDate;
  final String? endDate;
  final String? startTime;
  final String? endTime;

  const DigitalCertificate({
    required this.id,
    required this.volunteerId,
    required this.convocatoriaId,
    this.organizationId,
    required this.verificationHash,
    this.issuerSignature,
    required this.integrityVerified,
    required this.verificationMethod,
    required this.accreditedHours,
    this.pdfDownloadUrl,
    required this.issuedAt,
    required this.convocatoriaTitle,
    required this.organizationName,
    this.volunteerName,
    this.district,
    this.addressLine,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
  });

  factory DigitalCertificate.fromJson(Map<String, dynamic> json) {
    final hash = json['verificationHash']?.toString() ?? '';
    final verifiedFlag = json['integrityVerified'] as bool? ?? true;
    final convocatoriaId = (json['convocatoriaId'] as num?)?.toInt() ?? 0;
    final rawIssuedAt = json['issuedAt']?.toString() ?? '2026-11-20';
    final issuedDate =
        rawIssuedAt.length >= 10 ? rawIssuedAt.substring(0, 10) : rawIssuedAt;
    final rawTitle = json['convocatoriaTitle']?.toString().trim() ?? '';
    final rawOrg = json['organizationName']?.toString().trim() ?? '';

    return DigitalCertificate(
      id: (json['id'] as num?)?.toInt() ?? 0,
      volunteerId: (json['volunteerId'] as num?)?.toInt() ?? 0,
      convocatoriaId: convocatoriaId,
      organizationId: (json['organizationId'] as num?)?.toInt(),
      verificationHash: hash,
      issuerSignature: json['issuerSignature']?.toString(),
      integrityVerified: verifiedFlag && hash.isNotEmpty,
      verificationMethod: json['verificationMethod']?.toString() ??
          'SHA-256 + Server HMAC-SHA256',
      accreditedHours: (json['accreditedHours'] as num?)?.toInt() ?? 0,
      pdfDownloadUrl: json['pdfDownloadUrl']?.toString(),
      issuedAt: issuedDate,
      convocatoriaTitle:
          rawTitle.isNotEmpty ? rawTitle : 'Voluntariado #$convocatoriaId',
      organizationName: rawOrg.isNotEmpty ? rawOrg : 'Organización Aliada',
      volunteerName: _nonBlankOrNull(json['volunteerName']?.toString()),
      district: _nonBlankOrNull(json['district']?.toString()),
      addressLine: _nonBlankOrNull(json['addressLine']?.toString()),
      startDate: _nonBlankOrNull(json['startDate']?.toString()),
      endDate: _nonBlankOrNull(json['endDate']?.toString()),
      startTime: _nonBlankOrNull(json['startTime']?.toString()),
      endTime: _nonBlankOrNull(json['endTime']?.toString()),
    );
  }

  static String? _nonBlankOrNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }
}
