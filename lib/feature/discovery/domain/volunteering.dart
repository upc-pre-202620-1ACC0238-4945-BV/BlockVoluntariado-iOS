class Volunteering {
  final int id;
  final int organizationId;
  final String titulo;
  final String descripcion;
  final String causaType;
  final String totalVacantes;
  final String ocupadas;
  final String? fecha;
  final String endDate;
  final String horaInicio;
  final String horaFin;
  final String ubicacion;
  final String distrito;
  final double? latitude;
  final double? longitude;
  final String status;
  final String image;
  final int vacantes;

  const Volunteering({
    required this.id,
    this.organizationId = 1,
    required this.titulo,
    required this.descripcion,
    this.causaType = 'Social',
    this.totalVacantes = '10',
    this.ocupadas = '0',
    required this.fecha,
    this.endDate = '',
    this.horaInicio = '09:00',
    this.horaFin = '13:00',
    required this.ubicacion,
    this.distrito = 'Lima',
    this.latitude,
    this.longitude,
    this.status = 'PUBLICADA',
    required this.image,
    required this.vacantes,
  });

  int get availableVacancies {
    final total = int.tryParse(totalVacantes) ?? vacantes;
    final used = int.tryParse(ocupadas) ?? 0;
    final remaining = total - used;
    return remaining < 0 ? 0 : remaining;
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'organization_id': organizationId,
      'title': titulo,
      'description': descripcion,
      'causa_type': causaType,
      'total_vacancies': totalVacantes,
      'occupied_vacancies': ocupadas,
      'start_date': fecha ?? '',
      'end_date': endDate,
      'start_time': horaInicio,
      'end_time': horaFin,
      'address_line': ubicacion,
      'district': distrito,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }

  factory Volunteering.fromDbMap(Map<String, dynamic> map) {
    final totalStr = map['total_vacancies']?.toString() ?? '10';
    final usedStr = map['occupied_vacancies']?.toString() ?? '0';
    final total = int.tryParse(totalStr) ?? 10;
    final used = int.tryParse(usedStr) ?? 0;
    final id = (map['id'] as num?)?.toInt() ?? 0;

    return Volunteering(
      id: id,
      organizationId: (map['organization_id'] as num?)?.toInt() ?? 1,
      titulo: map['title']?.toString() ?? '',
      descripcion: map['description']?.toString() ?? '',
      causaType: map['causa_type']?.toString() ?? 'Social',
      totalVacantes: totalStr,
      ocupadas: usedStr,
      fecha: map['start_date']?.toString(),
      endDate: map['end_date']?.toString() ?? '',
      horaInicio: map['start_time']?.toString() ?? '09:00',
      horaFin: map['end_time']?.toString() ?? '13:00',
      ubicacion: map['address_line']?.toString() ?? '',
      distrito: map['district']?.toString() ?? 'Lima',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      status: map['status']?.toString() ?? 'PUBLICADA',
      image: id.isEven
          ? 'assets/images/volunteering_2.png'
          : 'assets/images/volunteering_1.png',
      vacantes: (total - used) < 0 ? 0 : (total - used),
    );
  }
}
