class OrganizationProfile {
  final int id;
  final int userId;
  final String email;
  final String organizationName;
  final String ruc;
  final String phoneNumber;
  final String district;
  final String address;
  final String description;
  final String website;

  const OrganizationProfile({
    required this.id,
    required this.userId,
    required this.email,
    required this.organizationName,
    required this.ruc,
    required this.phoneNumber,
    required this.district,
    required this.address,
    required this.description,
    required this.website,
  });

  factory OrganizationProfile.fromJson(Map<String, dynamic> json) {
    return OrganizationProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      email: json['email']?.toString() ?? '',
      organizationName: json['organizationName']?.toString() ?? '',
      ruc: json['ruc']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'organizationName': organizationName,
      'ruc': ruc,
      'phoneNumber': phoneNumber,
      'district': district,
      'address': address,
      'description': description,
      'website': website,
    };
  }
}
