import 'package:block_voluntariado/core/location_service.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:flutter/foundation.dart';

class DiscoveryViewModel extends ChangeNotifier {
  final GetVolunteeringUseCase useCase;
  final Volunteeringrepository? repository;
  final LocationService? locationService;
  final ApplicationApi? applicationApi;
  final SessionManager? sessionManager;

  DiscoveryViewModel({
    required this.useCase,
    this.repository,
    this.locationService,
    this.applicationApi,
    this.sessionManager,
  });

  List<Volunteering> volunteering = [];
  Set<int> favoriteIds = {};
  Map<int, String> appliedStatuses = {};
  GeoCoordinates userLocation = LocationService.defaultLima;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadVolunteering() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final session = sessionManager?.current;
      final isStudent =
          session != null && !session.isOrganization && session.volunteerId != null;

      final results = await Future.wait([
        useCase.execute(),
        repository?.getFavoriteIds() ?? Future.value(<int>{}),
        locationService?.getCurrentCoordinates() ??
            Future.value(LocationService.defaultLima),
        if (isStudent && applicationApi != null)
          applicationApi!
              .getVolunteerApplications(session.volunteerId!)
              .catchError((_) => const [])
        else
          Future.value(const []),
      ]);
      volunteering = results[0] as List<Volunteering>;
      favoriteIds = results[1] as Set<int>;
      userLocation = results[2] as GeoCoordinates;

      final apps = results[3] as List<dynamic>;
      final nextStatuses = <int, String>{};
      for (final item in apps) {
        nextStatuses[item.convocatoriaId as int] = item.status as String;
      }
      appliedStatuses = nextStatuses;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void markApplied(int convocatoriaId, String status) {
    final alreadyApplied = appliedStatuses.containsKey(convocatoriaId);
    appliedStatuses = {
      ...appliedStatuses,
      convocatoriaId: status,
    };
    if (!alreadyApplied) {
      volunteering = volunteering.map((item) {
        if (item.id != convocatoriaId) return item;
        final total = int.tryParse(item.totalVacantes) ?? item.vacantes;
        final currentUsed = int.tryParse(item.ocupadas) ?? 0;
        final nextUsed = (currentUsed + 1).clamp(0, total);
        final nextRemaining = (total - nextUsed).clamp(0, total);
        return Volunteering(
          id: item.id,
          organizationId: item.organizationId,
          titulo: item.titulo,
          descripcion: item.descripcion,
          causaType: item.causaType,
          totalVacantes: item.totalVacantes,
          ocupadas: nextUsed.toString(),
          fecha: item.fecha,
          endDate: item.endDate,
          horaInicio: item.horaInicio,
          horaFin: item.horaFin,
          ubicacion: item.ubicacion,
          distrito: item.distrito,
          latitude: item.latitude,
          longitude: item.longitude,
          status: nextRemaining == 0 ? 'CERRADA' : item.status,
          image: item.image,
          vacantes: nextRemaining,
        );
      }).toList();
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(int convocatoriaId) async {
    if (repository == null) return;
    favoriteIds = await repository!.toggleFavorite(convocatoriaId);
    notifyListeners();
  }

  double? distanceKmFor(Volunteering item) {
    final lat = item.latitude;
    final lon = item.longitude;
    if (lat == null || lon == null) return null;
    return DistanceCalculator.haversineKm(
      userLocation.latitude,
      userLocation.longitude,
      lat,
      lon,
    );
  }
}
