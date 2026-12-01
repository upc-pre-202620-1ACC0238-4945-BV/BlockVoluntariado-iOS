import 'package:block_voluntariado/feature/auth/domain/ong.dart';

class OngDto {
  final String id;
  final String password;
  final String email;
  final String nameCorporation;

  const OngDto({
    required this.id,
    required this.password,
    required this.email,
    required this.nameCorporation,
  });

  factory OngDto.fromJson(Map<String, dynamic> json) {
    return OngDto(
      id: json['id']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      nameCorporation: json['nameCorporation']?.toString() ?? '',
    );
  }

  Ong toDomain() {
    return Ong(
      id: id,
      password: password,
      email: email,
      nameCorporation: nameCorporation,
    );
  }
}
