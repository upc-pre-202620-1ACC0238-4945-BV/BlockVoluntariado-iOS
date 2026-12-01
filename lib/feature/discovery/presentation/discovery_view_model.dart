import 'package:block_voluntariado/core/location_service.dart';
import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:flutter/foundation.dart';

class DiscoveryViewModel extends ChangeNotifier {
  final GetVolunteeringUseCase useCase;
  final Volunteeringrepository? repository;
  final LocationService? locationService;

  DiscoveryViewModel({
    required this.useCase,
    this.repository,
    this.locationService,
  });

  List<Volunteering> volunteering = [];
  Set<int> favoriteIds = {};
  GeoCoordinates userLocation = LocationService.defaultLima;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadVolunteering() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        useCase.execute(),
        repository?.getFavoriteIds() ?? Future.value(<int>{}),
        locationService?.getCurrentCoordinates() ??
            Future.value(LocationService.defaultLima),
      ]);
      volunteering = results[0] as List<Volunteering>;
      favoriteIds = results[1] as Set<int>;
      userLocation = results[2] as GeoCoordinates;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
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
