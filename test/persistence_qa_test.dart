import 'dart:convert';

import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/peru_districts.dart';
import 'package:block_voluntariado/core/schedule_utils.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/certificates/domain/digital_certificate.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/certificate_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/evaluacion_api.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_dao.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_repository_impl.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_api.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_store.dart';
import 'package:flutter/services.dart';
import 'package:block_voluntariado/feature/profile/domain/organization_profile.dart';
import 'package:block_voluntariado/feature/profile/domain/volunteer_profile.dart';
import 'package:block_voluntariado/feature/profile/infrastructure/profile_api.dart';
import 'package:block_voluntariado/feature/volunteering/infrastructure/organization_activity_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryVolunteeringDao extends VolunteeringDao {
  final List<Volunteering> items = [];

  _InMemoryVolunteeringDao() : super(appDatabase: AppDatabase());

  @override
  Future<List<Volunteering>> getCachedConvocatorias() async =>
      List<Volunteering>.from(items);

  @override
  Future<void> replaceConvocatorias(List<Volunteering> next) async {
    items
      ..clear()
      ..addAll(next);
  }

  @override
  Future<void> upsertConvocatoria(Volunteering item) async {
    items.removeWhere((e) => e.id == item.id);
    items.insert(0, item);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthApi persistence contract', () {
    test('registers ONG via /v1/auth/register/ong and signs in with username',
        () async {
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        final body = jsonDecode(request.body) as Map<String, dynamic>;

        if (request.url.path.endsWith('/v1/auth/register/ong')) {
          expect(body['email'], equals('ong@lima.org'));
          expect(body['password'], equals('Secret123!'));
          return http.Response(
            jsonEncode({
              'id': 12,
              'username': 'ong@lima.org',
              'roles': ['ROLE_ORGANIZATION'],
            }),
            201,
          );
        }

        if (request.url.path.endsWith('/v1/auth/login')) {
          expect(body['username'], equals('ong@lima.org'));
          expect(body.containsKey('email'), isFalse);
          return http.Response(
            jsonEncode({
              'id': 12,
              'username': 'ong@lima.org',
              'token': 'jwt-ong-123',
              'roles': ['ROLE_ORGANIZATION'],
              'volunteerId': null,
            }),
            200,
          );
        }

        return http.Response('Not found', 404);
      });

      final sessionManager = SessionManager();
      final api = AuthApi(sessionManager: sessionManager, client: client);

      final session = await api.register(
        email: 'ong@lima.org',
        password: 'Secret123!',
        fullName: 'ONG Lima',
        role: 'ROLE_ORGANIZATION',
      );

      expect(requests, [
        'POST /api/v1/auth/register/ong',
        'POST /api/v1/auth/login',
      ]);
      expect(session.token, equals('jwt-ong-123'));
      expect(session.isOrganization, isTrue);
      expect(sessionManager.current?.userId, equals(12));
    });

    test('throws on HTTP 401/409 instead of saving fake offline session',
        () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Username or email already exists'}),
          409,
        );
      });

      final sessionManager = SessionManager();
      final api = AuthApi(sessionManager: sessionManager, client: client);

      await expectLater(
        api.register(
          email: 'dup@upc.edu.pe',
          password: 'Secret123!',
          fullName: 'Ana Perez',
          role: 'ROLE_STUDENT',
        ),
        throwsException,
      );
      expect(sessionManager.current, isNull);
    });
  });

  group('VolunteeringApi & Repository persistence QA', () {
    test('POST /v1/convocatorias (201) + PATCH /publicar (200) and GET list',
        () async {
      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-ong',
          userId: 2,
          volunteerId: null,
          email: 'ong@techo.org',
          fullName: 'TECHO',
          role: 'ROLE_ORGANIZATION',
        ),
      );

      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'POST' &&
            request.url.path.endsWith('/v1/convocatorias')) {
          expect(request.headers['Authorization'], equals('Bearer jwt-ong'));
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['title'], equals('Park Cleanup'));
          expect((body['horario'] as Map)['startDate'], equals('2026-12-10'));
          expect((body['ubicacion'] as Map)['district'], equals('Miraflores'));
          return http.Response(
            jsonEncode({
              'id': 99,
              'organizationId': 2,
              'title': 'Park Cleanup',
              'description': 'Clean park',
              'causeType': 'Environment',
              'totalVacancies': 20,
              'occupiedVacancies': 0,
              'horario': {
                'startDate': '2026-12-10',
                'endDate': '2026-12-10',
                'startTime': '09:00',
                'endTime': '13:00',
              },
              'ubicacion': {
                'district': 'Miraflores',
                'addressLine': 'Parque Kennedy',
                'latitude': -12.1219,
                'longitude': -77.0297,
              },
              'status': 'BORRADOR',
            }),
            201,
          );
        }

        if (request.method == 'PATCH' &&
            request.url.path.endsWith('/v1/convocatorias/99/publicar')) {
          expect(request.headers['Authorization'], equals('Bearer jwt-ong'));
          return http.Response(
            jsonEncode({
              'id': 99,
              'organizationId': 2,
              'title': 'Park Cleanup',
              'description': 'Clean park',
              'causeType': 'Environment',
              'totalVacancies': 20,
              'occupiedVacancies': 0,
              'horario': {
                'startDate': '2026-12-10',
                'endDate': '2026-12-10',
                'startTime': '09:00',
                'endTime': '13:00',
              },
              'ubicacion': {
                'district': 'Miraflores',
                'addressLine': 'Parque Kennedy',
                'latitude': -12.1219,
                'longitude': -77.0297,
              },
              'status': 'PUBLICADA',
            }),
            200,
          );
        }

        if (request.method == 'GET' &&
            request.url.path.endsWith('/v1/convocatorias')) {
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'organizationId': 2,
                'title': 'Existing Opportunity',
                'description': 'Seeded',
                'causeType': 'Education',
                'totalVacancies': 10,
                'occupiedVacancies': 0,
                'status': 'PUBLICADA',
              },
              {
                'id': 99,
                'organizationId': 2,
                'title': 'Park Cleanup',
                'description': 'Clean park',
                'causeType': 'Environment',
                'totalVacancies': 20,
                'occupiedVacancies': 0,
                'status': 'PUBLICADA',
              },
            ]),
            200,
          );
        }

        return http.Response('Not found', 404);
      });

      final dao = _InMemoryVolunteeringDao();
      final api = VolunteeringApi(sessionManager: sessionManager, client: client);
      final repo = Volunteeringrepositoryimpl(api: api, dao: dao);

      final created = await repo.createVolunteering(
        organizationId: 2,
        title: 'Park Cleanup',
        description: 'Clean park',
        causeType: 'Environment',
        totalVacancies: 20,
        startDate: '2026-12-10',
        endDate: '2026-12-10',
        startTime: '09:00',
        endTime: '13:00',
        addressLine: 'Parque Kennedy',
        district: 'Miraflores',
        latitude: -12.1219,
        longitude: -77.0297,
      );

      expect(created.id, equals(99));
      expect(created.status, equals('PUBLICADA'));

      final list = await repo.getVolunteering();
      expect(list.length, equals(2));
      expect(dao.items.length, equals(2));
      expect(requests, [
        'POST /api/v1/convocatorias',
        'PATCH /api/v1/convocatorias/99/publicar',
        'GET /api/v1/convocatorias',
      ]);
    });

    for (final statusCode in [400, 401, 500]) {
      test('createVolunteering throws on HTTP $statusCode without faking cache',
          () async {
        final sessionManager = SessionManager();
        await sessionManager.save(
          const UserSession(
            token: 'jwt-ong',
            userId: 2,
            volunteerId: null,
            email: 'ong@techo.org',
            fullName: 'TECHO',
            role: 'ROLE_ORGANIZATION',
          ),
        );

        final client = MockClient((_) async {
          return http.Response(
            jsonEncode({'message': 'Error $statusCode'}),
            statusCode,
          );
        });

        final dao = _InMemoryVolunteeringDao();
        final api =
            VolunteeringApi(sessionManager: sessionManager, client: client);
        final repo = Volunteeringrepositoryimpl(api: api, dao: dao);

        await expectLater(
          repo.createVolunteering(
            organizationId: 2,
            title: 'Should Fail',
            description: 'Desc',
            causeType: 'Environment',
            totalVacancies: 10,
            startDate: '2026-12-10',
            endDate: '2026-12-10',
            startTime: '09:00',
            endTime: '13:00',
            addressLine: 'Lima',
            district: 'Miraflores',
          ),
          throwsException,
        );
        expect(dao.items, isEmpty);
      });
    }
  });

  group('Applications & Certificates API contract', () {
    test('CertificateApi fetches /v1/volunteers/{id}/certificados cleanly',
        () async {
      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-student',
          userId: 1,
          volunteerId: 5,
          email: 'student@upc.edu.pe',
          fullName: 'Student',
          role: 'ROLE_STUDENT',
        ),
      );

      final client = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/volunteers/5/certificados'));
        return http.Response('[]', 200);
      });

      final api = CertificateApi(sessionManager: sessionManager, client: client);
      final certs = await api.getVolunteerCertificates(5);
      expect(certs, isEmpty);
    });

    test('ApplicationApi throws on 401 when applying without valid session',
        () async {
      final sessionManager = SessionManager();
      final client = MockClient((_) async => http.Response('', 401));
      final api = ApplicationApi(
        sessionManager: sessionManager,
        appDatabase: AppDatabase(),
        client: client,
      );

      await expectLater(
        api.apply(
          convocatoriaId: 1,
          convocatoriaTitle: 'Cleanup',
          motivation: 'Ready',
        ),
        throwsException,
      );
    });

    test('Organization project management, applicants, activity, and certificates',
        () async {
      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-ong',
          userId: 2,
          volunteerId: null,
          email: 'ong@techo.org',
          fullName: 'TECHO',
          role: 'ROLE_ORGANIZATION',
        ),
      );

      final client = MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'GET' &&
            path.endsWith('/v1/convocatorias/organization/2')) {
          return http.Response(
            jsonEncode([
              {
                'id': 33,
                'organizationId': 2,
                'title': 'Org Project',
                'description': 'Desc',
                'causeType': 'Environment',
                'totalVacancies': 15,
                'occupiedVacancies': 0,
                'status': 'PUBLICADA',
              }
            ]),
            200,
          );
        }
        if (request.method == 'PATCH' &&
            path.endsWith('/v1/convocatorias/33/cerrar')) {
          return http.Response(
            jsonEncode({
              'id': 33,
              'organizationId': 2,
              'title': 'Org Project',
              'description': 'Desc',
              'causeType': 'Environment',
              'totalVacancies': 15,
              'occupiedVacancies': 0,
              'status': 'CERRADA',
            }),
            200,
          );
        }
        if (request.method == 'GET' &&
            path.endsWith('/v1/convocatorias/33/postulantes')) {
          return http.Response(
            jsonEncode([
              {
                'id': 55,
                'convocatoriaId': 33,
                'volunteerId': 7,
                'status': 'PENDIENTE',
                'motivationMessage': 'Quiero ayudar en reforestación',
              }
            ]),
            200,
          );
        }
        if (request.method == 'PATCH' &&
            path.endsWith('/v1/postulaciones/55/aceptar')) {
          return http.Response(
            jsonEncode({
              'id': 55,
              'convocatoriaId': 33,
              'volunteerId': 7,
              'status': 'ACEPTADA',
            }),
            200,
          );
        }
        if (request.method == 'GET' &&
            path.endsWith('/v1/actividades/convocatoria/33')) {
          return http.Response('', 404);
        }
        if (request.method == 'POST' && path.endsWith('/v1/actividades')) {
          return http.Response(
            jsonEncode({
              'id': 11,
              'convocatoriaId': 33,
              'titulo': 'Org Project',
              'status': 'PLANIFICADA',
              'fechaActividad': '2026-12-10',
              'asistencias': [],
            }),
            201,
          );
        }
        if (request.method == 'POST' &&
            path.endsWith('/v1/volunteers/7/certificados')) {
          return http.Response(
            jsonEncode({
              'id': 91,
              'volunteerId': 7,
              'convocatoriaId': 33,
              'verificationHash': 'hash-org-91',
              'accreditedHours': 4,
            }),
            201,
          );
        }
        return http.Response('Not found', 404);
      });

      final volApi =
          VolunteeringApi(sessionManager: sessionManager, client: client);
      final appApi = ApplicationApi(
        sessionManager: sessionManager,
        appDatabase: AppDatabase(),
        client: client,
      );
      final actApi = OrganizationActivityApi(
        sessionManager: sessionManager,
        client: client,
      );
      final certApi =
          CertificateApi(sessionManager: sessionManager, client: client);

      final projects = await volApi.getOrganizationVolunteering(2);
      expect(projects.length, equals(1));
      final closed = await volApi.closeVolunteering(33);
      expect(closed.status, equals('CERRADA'));

      final applicants = await appApi.getConvocatoriaApplicants(33);
      expect(applicants.first.volunteerId, equals(7));
      expect(
        applicants.first.motivation,
        equals('Quiero ayudar en reforestación'),
      );
      final accepted = await appApi.acceptApplication(55);
      expect(accepted.status, equals('ACEPTADA'));

      final activity = await actApi.getOrCreateByConvocatoria(
        convocatoriaId: 33,
        titulo: 'Org Project',
        fechaActividad: '2026-12-10',
      );
      expect(activity.id, equals(11));

      final cert = await certApi.issueCertificate(
        volunteerId: 7,
        convocatoriaId: 33,
        accreditedHours: 4,
      );
      expect(cert.verificationHash, equals('hash-org-91'));
    });

    test('calculates real schedule hours, maps enriched certificate & NGO profile',
        () async {
      expect(
        calculateScheduleHours(
          startDate: '2026-12-10',
          endDate: '2026-12-12',
          startTime: '09:00',
          endTime: '13:00',
        ),
        equals(12),
      );
      expect(kPeruDistricts.contains('Miraflores'), isTrue);
      expect(kPeruDistricts.contains('Arequipa'), isTrue);

      final cert = DigitalCertificate.fromJson({
        'id': 20,
        'volunteerId': 7,
        'convocatoriaId': 33,
        'verificationHash': 'abc123',
        'accreditedHours': 12,
        'convocatoriaTitle': 'Limpieza Costera',
        'organizationName': 'EcoLima ONG',
        'volunteerName': 'Ana Perez',
        'district': 'Chorrillos',
      });
      expect(cert.convocatoriaTitle, equals('Limpieza Costera'));
      expect(cert.organizationName, equals('EcoLima ONG'));
      expect(cert.volunteerName, equals('Ana Perez'));

      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-ong',
          userId: 2,
          volunteerId: null,
          email: 'ong@techo.org',
          fullName: 'TECHO',
          role: 'ROLE_ORGANIZATION',
        ),
      );
      final client = MockClient((request) async {
        if (request.method == 'PUT' &&
            request.url.path.endsWith('/v1/organizations/me')) {
          return http.Response(
            jsonEncode({
              'id': 1,
              'userId': 2,
              'email': 'ong@techo.org',
              'organizationName': 'TECHO Peru',
              'ruc': '20555555551',
              'phoneNumber': '999888777',
              'district': 'Miraflores',
              'address': 'Av. Pardo 100',
              'description': 'Vivienda social',
              'website': 'https://techo.org',
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final profileApi = ProfileApi(
        sessionManager: sessionManager,
        appDatabase: AppDatabase(),
        client: client,
      );
      final updated = await profileApi.updateMyOrganizationProfile(
        const OrganizationProfile(
          id: 1,
          userId: 2,
          email: 'ong@techo.org',
          organizationName: 'TECHO Peru',
          ruc: '20555555551',
          phoneNumber: '999888777',
          district: 'Miraflores',
          address: 'Av. Pardo 100',
          description: 'Vivienda social',
          website: 'https://techo.org',
        ),
      );
      expect(updated.organizationName, equals('TECHO Peru'));
      expect(sessionManager.current?.fullName, equals('TECHO Peru'));
    });

    test('parses DigitalCertificate organizationId and updates student DNI/preferences', () async {
      final cert = DigitalCertificate.fromJson({
        'id': 9,
        'volunteerId': 3,
        'convocatoriaId': 7,
        'organizationId': 42,
        'verificationHash': 'abc-hash',
        'integrityVerified': true,
        'accreditedHours': 6,
        'issuedAt': '2026-11-25',
        'convocatoriaTitle': 'Reforestacion Surco',
        'organizationName': 'Verde ONG',
      });
      expect(cert.organizationId, equals(42));

      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-vol',
          userId: 5,
          volunteerId: 3,
          email: 'vol@upc.edu.pe',
          fullName: 'Ana Perez',
          role: 'ROLE_VOLUNTEER',
        ),
      );
      final client = MockClient((request) async {
        final body = request.body.isNotEmpty
            ? jsonDecode(request.body) as Map<String, dynamic>
            : <String, dynamic>{};
        if (request.method == 'PUT' &&
            request.url.path.endsWith('/v1/volunteers/3/profile')) {
          expect(body['dniDocument'], equals('76543210'));
          expect(body['studentCode'], equals('U20249999'));
          return http.Response(
            jsonEncode({
              'id': 3,
              'userId': 5,
              'firstName': 'Ana',
              'lastName': 'Perez',
              'dniDocument': '76543210',
              'universityName': 'UPC',
              'studentCode': 'U20249999',
              'phoneNumber': '999777666',
              'accumulatedHours': 6,
              'preferences': {
                'causes': ['Educación'],
                'availability': 'Fines de semana',
                'preferredModality': 'Presencial',
              },
            }),
            200,
          );
        }
        if (request.method == 'PUT' &&
            request.url.path.endsWith('/v1/volunteers/3/preferences')) {
          expect(body['causes'], equals(['Medio Ambiente', 'Educación']));
          expect(body['availability'], equals('Fines de semana'));
          expect(body['preferredModality'], equals('Híbrido'));
          return http.Response(
            jsonEncode({
              'id': 3,
              'userId': 5,
              'firstName': 'Ana',
              'lastName': 'Perez',
              'dniDocument': '76543210',
              'universityName': 'UPC',
              'studentCode': 'U20249999',
              'phoneNumber': '999777666',
              'accumulatedHours': 6,
              'preferences': {
                'causes': ['Medio Ambiente', 'Educación'],
                'availability': 'Fines de semana',
                'preferredModality': 'Híbrido',
              },
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final profileApi = ProfileApi(
        sessionManager: sessionManager,
        appDatabase: AppDatabase(),
        client: client,
      );
      final updatedProfile = await profileApi.updateProfile(
        const VolunteerProfile(
          id: 3,
          userId: 5,
          firstName: 'Ana',
          lastName: 'Perez',
          dniDocument: '76543210',
          universityName: 'UPC',
          studentCode: 'U20249999',
          phoneNumber: '999777666',
          accumulatedHours: 6,
          causes: ['Educación'],
          availability: 'Fines de semana',
          preferredModality: 'Presencial',
        ),
      );
      expect(updatedProfile.dniDocument, equals('76543210'));

      final updatedPrefs = await profileApi.updatePreferences(
        volunteerId: 3,
        causes: const ['Medio Ambiente', 'Educación'],
        availability: 'Fines de semana',
        preferredModality: 'Híbrido',
      );
      expect(updatedPrefs.causes, equals(['Medio Ambiente', 'Educación']));
      expect(updatedPrefs.preferredModality, equals('Híbrido'));
    });

    test('fetches evaluations, participant ratings, and notifications', () async {
      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-ong',
          userId: 12,
          volunteerId: null,
          email: 'ong@lima.org',
          fullName: 'EcoLima ONG',
          role: 'ROLE_ORGANIZATION',
        ),
      );
      final client = MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path.endsWith('/v1/evaluaciones/target/12')) {
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'evaluadorId': 3,
                'evaluadoId': 12,
                'tipoEvaluador': 'VOLUNTARIO',
                'score': 5,
                'feedback': 'Excelente experiencia',
                'fecha': '2026-11-28T10:00:00',
                'evaluadorName': 'Ana Perez',
                'evaluadorUsername': 'anaperez@upc.edu.pe',
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/v1/evaluaciones/convocatoria/7/participantes')) {
          return http.Response(
            jsonEncode([
              {
                'volunteerId': 3,
                'volunteerName': 'Ana Perez',
                'volunteerUsername': 'anaperez@upc.edu.pe',
                'averageScore': 5.0,
                'totalReviews': 1,
                'reviews': [],
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/v1/usuarios/12/notificaciones')) {
          return http.Response(
            jsonEncode([
              {
                'id': 50,
                'userId': 12,
                'title': 'Nueva postulación recibida',
                'message': 'Ana Perez se postuló a Limpieza Costera.',
                'type': 'POSTULACION',
                'isRead': false,
                'sentAt': '2026-12-01T18:30:00',
              },
            ]),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final evaluacionApi =
          EvaluacionApi(sessionManager: sessionManager, client: client);
      final reviews = await evaluacionApi.getReviewsByTarget(12);
      expect(reviews.length, equals(1));
      expect(reviews.first.evaluadorUsername, equals('anaperez@upc.edu.pe'));

      final participants =
          await evaluacionApi.getParticipantRatingsByConvocatoria(7);
      expect(participants.length, equals(1));
      expect(participants.first.volunteerUsername, equals('anaperez@upc.edu.pe'));

      final notificationApi =
          NotificationApi(sessionManager: sessionManager, client: client);
      final notifs = await notificationApi.getUserNotifications(12);
      expect(notifs.length, equals(1));
      expect(notifs.first.isRead, isFalse);

      final repo = Volunteeringrepositoryimpl(dao: _InMemoryVolunteeringDao());
      final vm = DiscoveryViewModel(useCase: GetVolunteeringUseCase(repository: repo));
      vm.volunteering = [
        const Volunteering(
          id: 7,
          organizationId: 2,
          titulo: 'AprendeMas',
          descripcion: 'Tutoring',
          totalVacantes: '5',
          ocupadas: '1',
          fecha: '2026-12-10',
          ubicacion: 'Lima',
          image: 'assets/images/volunteering_1.png',
          vacantes: 4,
        ),
      ];
      vm.markApplied(7, 'PENDIENTE');
      expect(vm.volunteering.first.ocupadas, equals('2'));
      expect(vm.volunteering.first.availableVacancies, equals(3));
    });

    test('NotificationStore triggers sound once for batch of fresh unread notifications', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final methodCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.bv.blockvoluntariado/notifications'),
        (call) async {
          methodCalls.add(call);
          return true;
        },
      );

      final sessionManager = SessionManager();
      await sessionManager.save(
        const UserSession(
          token: 'jwt-student',
          userId: 99,
          volunteerId: 15,
          email: 'est@upc.edu.pe',
          fullName: 'Lucia Vega',
          role: 'ROLE_STUDENT',
        ),
      );
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/v1/usuarios/99/notificaciones')) {
          return http.Response(
            jsonEncode([
              {
                'id': 101,
                'userId': 99,
                'title': 'Postulacion aceptada',
                'message': 'Fuiste aceptada.',
                'type': 'POSTULACION',
                'isRead': false,
                'sentAt': '2026-12-01T19:00:00',
              },
              {
                'id': 102,
                'userId': 99,
                'title': 'Actividad iniciada',
                'message': 'Ya puedes marcar asistencia.',
                'type': 'ACTIVIDAD',
                'isRead': false,
                'sentAt': '2026-12-01T19:01:00',
              },
            ]),
            200,
          );
        }
        if (request.url.path.endsWith('/v1/usuarios/99/preferencias-notificaciones')) {
          return http.Response(
            jsonEncode({
              'userId': 99,
              'emailEnabled': true,
              'pushEnabled': true,
              'causeAlerts': true,
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final store = NotificationStore(
        api: NotificationApi(sessionManager: sessionManager, client: client),
        sessionManager: sessionManager,
      );
      await store.refresh();

      final notifyCalls = methodCalls.where((c) => c.method == 'notify').toList();
      expect(notifyCalls.length, equals(2));
      expect((notifyCalls[0].arguments as Map)['playSound'], isTrue);
      expect((notifyCalls[1].arguments as Map)['playSound'], isFalse);

      methodCalls.clear();
      await store.refresh(silent: true);
      expect(methodCalls.where((c) => c.method == 'notify'), isEmpty);
    });
  });
}
