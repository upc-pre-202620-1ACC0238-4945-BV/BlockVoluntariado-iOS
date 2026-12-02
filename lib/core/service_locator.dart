import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/location_service.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/certificate_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/evaluacion_api.dart';
import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_dao.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_repository_impl.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_api.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_store.dart';
import 'package:block_voluntariado/feature/profile/infrastructure/profile_api.dart';
import 'package:block_voluntariado/feature/volunteering/infrastructure/organization_activity_api.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  if (getIt.isRegistered<AppSettings>()) return;

  getIt.registerLazySingleton<AppSettings>(() => AppSettings());
  getIt.registerLazySingleton<SessionManager>(() => SessionManager());
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());
  getIt.registerLazySingleton<LocationService>(() => LocationService());
  getIt.registerLazySingleton<NominatimGeocoder>(() => NominatimGeocoder());

  getIt.registerLazySingleton<AuthApi>(
    () => AuthApi(
      sessionManager: getIt<SessionManager>(),
      appDatabase: getIt<AppDatabase>(),
    ),
  );

  getIt.registerLazySingleton<VolunteeringDao>(
    () => VolunteeringDao(
      appDatabase: getIt<AppDatabase>(),
      sessionManager: getIt<SessionManager>(),
    ),
  );
  getIt.registerLazySingleton<VolunteeringApi>(
    () => VolunteeringApi(sessionManager: getIt<SessionManager>()),
  );
  getIt.registerLazySingleton<Volunteeringrepository>(
    () => Volunteeringrepositoryimpl(
      api: getIt<VolunteeringApi>(),
      dao: getIt<VolunteeringDao>(),
    ),
  );
  getIt.registerLazySingleton<GetVolunteeringUseCase>(
    () => GetVolunteeringUseCase(repository: getIt<Volunteeringrepository>()),
  );
  getIt.registerLazySingleton<ApplicationApi>(
    () => ApplicationApi(
      sessionManager: getIt<SessionManager>(),
      appDatabase: getIt<AppDatabase>(),
    ),
  );
  getIt.registerFactory<DiscoveryViewModel>(
    () => DiscoveryViewModel(
      useCase: getIt<GetVolunteeringUseCase>(),
      repository: getIt<Volunteeringrepository>(),
      locationService: getIt<LocationService>(),
      applicationApi: getIt<ApplicationApi>(),
      sessionManager: getIt<SessionManager>(),
    ),
  );
  getIt.registerLazySingleton<CertificateApi>(
    () => CertificateApi(sessionManager: getIt<SessionManager>()),
  );
  getIt.registerLazySingleton<EvaluacionApi>(
    () => EvaluacionApi(sessionManager: getIt<SessionManager>()),
  );
  getIt.registerLazySingleton<NotificationApi>(
    () => NotificationApi(sessionManager: getIt<SessionManager>()),
  );
  getIt.registerLazySingleton<NotificationStore>(
    () => NotificationStore(
      api: getIt<NotificationApi>(),
      sessionManager: getIt<SessionManager>(),
    ),
  );
  getIt.registerLazySingleton<ProfileApi>(
    () => ProfileApi(
      sessionManager: getIt<SessionManager>(),
      appDatabase: getIt<AppDatabase>(),
    ),
  );
  getIt.registerLazySingleton<OrganizationActivityApi>(
    () => OrganizationActivityApi(sessionManager: getIt<SessionManager>()),
  );
}
