import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';

abstract class Volunteeringrepository {
  Future<List<Volunteering>> getVolunteering();
}