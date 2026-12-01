class DigitalCertificate {
  final int id;
  final int volunteerId;
  final int convocatoriaId;
  final String verificationHash;
  final String? issuerSignature;
  final bool integrityVerified;
  final String verificationMethod;
  final int accreditedHours;
  final String? pdfDownloadUrl;
  final String issuedAt;
  final String convocatoriaTitle;
  final String organizationName;

  const DigitalCertificate({
    required this.id,
    required this.volunteerId,
    required this.convocatoriaId,
    required this.verificationHash,
    this.issuerSignature,
    required this.integrityVerified,
    required this.verificationMethod,
    required this.accreditedHours,
    this.pdfDownloadUrl,
    required this.issuedAt,
    required this.convocatoriaTitle,
    required this.organizationName,
  });

  factory DigitalCertificate.fromJson(Map<String, dynamic> json) {
    final hash = json['verificationHash']?.toString() ?? '';
    final verifiedFlag = json['integrityVerified'] as bool? ?? true;
    final convocatoriaId = (json['convocatoriaId'] as num?)?.toInt() ?? 0;

    return DigitalCertificate(
      id: (json['id'] as num?)?.toInt() ?? 0,
      volunteerId: (json['volunteerId'] as num?)?.toInt() ?? 0,
      convocatoriaId: convocatoriaId,
      verificationHash: hash,
      issuerSignature: json['issuerSignature']?.toString(),
      integrityVerified: verifiedFlag && hash.isNotEmpty,
      verificationMethod: json['verificationMethod']?.toString() ??
          'SHA-256 + Server HMAC-SHA256',
      accreditedHours: (json['accreditedHours'] as num?)?.toInt() ?? 0,
      pdfDownloadUrl: json['pdfDownloadUrl']?.toString(),
      issuedAt: json['issuedAt']?.toString() ?? '2026-11-20',
      convocatoriaTitle: json['convocatoriaTitle']?.toString() ??
          'University Volunteering #$convocatoriaId',
      organizationName:
          json['organizationName']?.toString() ?? 'BlockVoluntariado Partner',
    );
  }
}
