import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';

class VolunteeringDto {
  final int id;
  final int organizationId;
  final String title;
  final String description;
  final String causaType;
  final String totalVacancies;
  final String occupiedVacancies;
  final String startDate;
  final String endDate;
  final String startTime;
  final String endTime;
  final String addressLine;
  final String district;
  final double? latitude;
  final double? longitude;
  final String status;

  const VolunteeringDto({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.description,
    required this.causaType,
    required this.totalVacancies,
    required this.occupiedVacancies,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.addressLine,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.status,
  });

  factory VolunteeringDto.fromJson(Map<String, dynamic> json) {
    final horario = json['horario'] as Map<String, dynamic>?;
    final ubicacion = json['ubicacion'] as Map<String, dynamic>?;

    return VolunteeringDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      organizationId: (json['organizationId'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      causaType:
          (json['causaType'] ?? json['causeType'] ?? 'Social').toString(),
      totalVacancies: json['totalVacancies']?.toString() ?? '10',
      occupiedVacancies: json['occupiedVacancies']?.toString() ?? '0',
      startDate: horario?['startDate']?.toString() ?? '2026-11-20',
      endDate: horario?['endDate']?.toString() ?? '2026-11-20',
      startTime: horario?['startTime']?.toString() ?? '09:00',
      endTime: horario?['endTime']?.toString() ?? '13:00',
      addressLine:
          (ubicacion?['addressLine'] ?? ubicacion?['address'] ?? 'Lima')
              .toString(),
      district: ubicacion?['district']?.toString() ?? 'Lima',
      latitude: (ubicacion?['latitude'] as num?)?.toDouble(),
      longitude: (ubicacion?['longitude'] as num?)?.toDouble(),
      status: json['status']?.toString() ?? 'PUBLICADA',
    );
  }

  Volunteering toDomain() {
    final total = int.tryParse(totalVacancies) ?? 10;
    final used = int.tryParse(occupiedVacancies) ?? 0;
    final remaining = (total - used) < 0 ? 0 : (total - used);

    return Volunteering(
      id: id,
      organizationId: organizationId,
      titulo: title,
      descripcion: description,
      causaType: causaType,
      totalVacantes: totalVacancies,
      ocupadas: occupiedVacancies,
      fecha: startDate,
      endDate: endDate,
      horaInicio: startTime,
      horaFin: endTime,
      ubicacion: addressLine,
      distrito: district,
      latitude: latitude,
      longitude: longitude,
      status: status,
      image: id.isEven
          ? 'assets/images/volunteering_2.png'
          : 'assets/images/volunteering_1.png',
      vacantes: remaining,
    );
  }
}
