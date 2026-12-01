import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';

class GetVolunteeringUseCase {
  final Volunteeringrepository repository;

  const GetVolunteeringUseCase({required this.repository});

  Future<List<Volunteering>> execute() {
    return repository.getVolunteering();
  }
}
