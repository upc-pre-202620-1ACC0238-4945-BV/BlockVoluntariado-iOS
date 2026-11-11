import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';

class GetVolunteeringUseCase{    
    final Volunteeringrepository repository; //atributo
    const new({required this.repository}); //constructor

    Future<List<Volunteering>> execute() async {
        return await repository.getVolunteering();
    }
} 