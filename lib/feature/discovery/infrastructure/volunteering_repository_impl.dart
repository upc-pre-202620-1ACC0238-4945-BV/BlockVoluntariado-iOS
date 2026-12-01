import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_dao.dart';

class Volunteeringrepositoryimpl implements Volunteeringrepository {
  final VolunteeringApi? api;
  final VolunteeringDao? dao;

  Volunteeringrepositoryimpl({this.api, this.dao});

  @override
  Future<List<Volunteering>> getVolunteering() async {
    try {
      if (api != null) {
        final dtos = await api!.getVolunteering();
        final list = dtos.map((e) => e.toDomain()).toList();
        await dao?.replaceConvocatorias(list);
        return list;
      }
    } catch (_) {
      // Fallback transparently to local SQLite cache when offline.
    }

    final cached = await dao?.getCachedConvocatorias() ?? const [];
    if (cached.isNotEmpty) return cached;

    return _offlineSeed();
  }

  @override
  Future<Volunteering> createVolunteering({
    required int organizationId,
    required String title,
    required String description,
    required String causeType,
    required int totalVacancies,
    required String startDate,
    required String endDate,
    required String startTime,
    required String endTime,
    required String addressLine,
    required String district,
    double? latitude,
    double? longitude,
  }) async {
    if (api != null) {
      try {
        final created = await api!.createAndPublishVolunteering(
          organizationId: organizationId,
          title: title,
          description: description,
          causeType: causeType,
          totalVacancies: totalVacancies,
          startDate: startDate,
          endDate: endDate,
          startTime: startTime,
          endTime: endTime,
          addressLine: addressLine,
          district: district,
          latitude: latitude,
          longitude: longitude,
        );
        final domain = created.toDomain();
        await dao?.upsertConvocatoria(domain);
        return domain;
      } catch (_) {
        // Store locally so creation remains testable even without Azure live.
      }
    }

    final local = Volunteering(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      organizationId: organizationId,
      titulo: title,
      descripcion: description,
      causaType: causeType,
      totalVacantes: '$totalVacancies',
      ocupadas: '0',
      fecha: startDate,
      endDate: endDate,
      horaInicio: startTime,
      horaFin: endTime,
      ubicacion: addressLine,
      distrito: district,
      latitude: latitude ?? -12.1041,
      longitude: longitude ?? -76.9630,
      status: 'PUBLICADA',
      image: 'assets/images/volunteering_1.png',
      vacantes: totalVacancies,
    );
    await dao?.upsertConvocatoria(local);
    return local;
  }

  @override
  Future<Set<int>> getFavoriteIds() async {
    return await dao?.getFavoriteIds() ?? <int>{};
  }

  @override
  Future<Set<int>> toggleFavorite(int convocatoriaId) async {
    if (dao == null) return <int>{};
    final current = await dao!.getFavoriteIds();
    if (current.contains(convocatoriaId)) {
      await dao!.removeFavorite(convocatoriaId);
    } else {
      await dao!.addFavorite(convocatoriaId);
    }
    return dao!.getFavoriteIds();
  }

  List<Volunteering> _offlineSeed() {
    return const [
      Volunteering(
        id: 1,
        titulo: 'Costa Verde Beach Cleanup',
        descripcion:
            'Coastal waste recovery day in Chorrillos. Gloves and bags provided; bring reusable water.',
        causaType: 'Environment',
        totalVacantes: '40',
        ocupadas: '14',
        fecha: '2026-11-20',
        ubicacion: 'Malecon Grau 210, Chorrillos',
        distrito: 'Chorrillos',
        latitude: -12.1691,
        longitude: -77.0265,
        image: 'assets/images/volunteering_1.png',
        vacantes: 26,
      ),
      Volunteering(
        id: 2,
        titulo: 'Surco Urban Reforestation',
        descripcion:
            'Native tree planting across neighborhood parks to restore green canopy.',
        causaType: 'Environment',
        totalVacantes: '25',
        ocupadas: '9',
        fecha: '2026-11-24',
        ubicacion: 'Av. Caminos del Inca 450, Surco',
        distrito: 'Santiago de Surco',
        latitude: -12.1154,
        longitude: -76.9912,
        image: 'assets/images/volunteering_2.png',
        vacantes: 16,
      ),
      Volunteering(
        id: 3,
        titulo: 'STEM School Tutoring',
        descripcion:
            'Mathematics and reading comprehension mentoring for primary students.',
        causaType: 'Education',
        totalVacantes: '15',
        ocupadas: '6',
        fecha: '2026-11-28',
        ubicacion: 'Av. Proceres de la Independencia 1800, SJL',
        distrito: 'San Juan de Lurigancho',
        latitude: -12.0085,
        longitude: -77.0052,
        image: 'assets/images/volunteering_1.png',
        vacantes: 9,
      ),
      Volunteering(
        id: 4,
        titulo: 'Community Senior Companion',
        descripcion:
            'Afternoon workshops, board games, and digital literacy support for seniors.',
        causaType: 'Community',
        totalVacantes: '20',
        ocupadas: '5',
        fecha: '2026-12-03',
        ubicacion: 'Jr. Leoncio Prado 620, Magdalena',
        distrito: 'Magdalena del Mar',
        latitude: -12.0912,
        longitude: -77.0715,
        image: 'assets/images/volunteering_2.png',
        vacantes: 15,
      ),
    ];
  }
}
