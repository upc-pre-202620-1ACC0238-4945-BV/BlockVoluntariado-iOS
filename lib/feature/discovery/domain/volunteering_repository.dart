import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';

abstract class Volunteeringrepository {
  Future<List<Volunteering>> getVolunteering();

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
  });

  Future<Set<int>> getFavoriteIds();

  Future<Set<int>> toggleFavorite(int convocatoriaId);
}
