import 'package:block_voluntariado/core/location_service.dart';
import 'package:block_voluntariado/core/qr_payload_parser.dart';
import 'package:block_voluntariado/feature/certificates/domain/digital_certificate.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DistanceCalculator', () {
    test('returns 0 km for identical coordinates', () {
      expect(
        DistanceCalculator.haversineKm(-12.1041, -76.9630, -12.1041, -76.9630),
        closeTo(0.0, 0.0001),
      );
    });

    test('computes approximate distance between UPC Monterrico and Miraflores', () {
      final km = DistanceCalculator.haversineKm(
        -12.1041,
        -76.9630,
        -12.1219,
        -77.0297,
      );
      expect(km, inInclusiveRange(7.0, 8.2));
    });
  });

  group('QrPayloadParser', () {
    test('extracts certificate hash from BV-CERT payload and /verificar/ URL', () {
      final hash = 'a' * 64;
      expect(
        QrPayloadParser.extractCertificateHash(
          QrPayloadParser.buildCertificatePayload(hash),
        ),
        equals(hash),
      );
      expect(
        QrPayloadParser.extractCertificateHash(
          'https://blockvoluntariado.org/api/v1/certificados/verificar/$hash?source=qr',
        ),
        equals(hash),
      );
    });

    test('extracts activity id and rejects invalid payloads', () {
      expect(
        QrPayloadParser.extractActivityId(
          QrPayloadParser.buildActivityPayload(42),
        ),
        equals(42),
      );
      expect(QrPayloadParser.extractCertificateHash('BV-ACT:42'), isNull);
      expect(QrPayloadParser.extractCertificateHash('   '), isNull);
    });
  });

  group('DTO mapping', () {
    test('VolunteeringDto maps nested horario and ubicacion correctly', () {
      final dto = VolunteeringDto.fromJson({
        'id': 12,
        'organizationId': 4,
        'title': 'Urban Tree Planting',
        'description': 'Surco park planting',
        'causeType': 'Environment',
        'totalVacancies': '30',
        'occupiedVacancies': '10',
        'horario': {
          'startDate': '2026-11-25',
          'endDate': '2026-11-25',
          'startTime': '09:00',
          'endTime': '13:00',
        },
        'ubicacion': {
          'addressLine': 'Av. Caminos del Inca 450',
          'district': 'Santiago de Surco',
          'latitude': -12.1154,
          'longitude': -76.9912,
        },
        'status': 'PUBLICADA',
      });

      final domain = dto.toDomain();
      expect(domain.titulo, equals('Urban Tree Planting'));
      expect(domain.availableVacancies, equals(20));
      expect(domain.distrito, equals('Santiago de Surco'));
      expect(domain.latitude, closeTo(-12.1154, 0.0001));
    });

    test('DigitalCertificate marks blank hash as unverified', () {
      final invalid = DigitalCertificate.fromJson({
        'id': 1,
        'volunteerId': 2,
        'convocatoriaId': 3,
        'verificationHash': '',
        'integrityVerified': true,
        'accreditedHours': 6,
      });
      expect(invalid.integrityVerified, isFalse);
    });
  });
}
