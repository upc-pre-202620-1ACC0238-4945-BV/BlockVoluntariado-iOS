import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';


class Volunteeringrepositoryimpl implements Volunteeringrepository {
  
  @override
  Future<List<Volunteering>> getVolunteering() async {
    await Future.delayed(Duration(seconds: 3));
   return const [
      Volunteering(
        id: 1,
        titulo: "Limpieza de playa en Chorrillos",
        descripcion:
            "Jornada de recojo de residuos en la Costa Verde. Se entregan guantes y bolsas, solo trae agua y protector solar.",
        ubicacion: "Chorrillos, Lima",
        fecha: "15 de noviembre, 8:00 a. m.",
        image: "assets/images/volunteering_1.png",
        vacantes: 40,
      ),
      Volunteering(
        id: 2,
        titulo: "Reforestación en Pachacámac",
        descripcion:
            "Siembra de árboles nativos en zonas áridas para recuperar áreas verdes y frenar la erosión del suelo.",
        ubicacion: "Pachacámac, Lima",
        fecha: "22 de noviembre, 7:30 a. m.",
        image: "assets/images/volunteering_2.png",
        vacantes: 25,
      ),
      Volunteering(
        id: 3,
        titulo: "Reforzamiento escolar para niños",
        descripcion:
            "Apoyo en matemática y comprensión lectora a niños de primaria en un comedor popular, dos tardes por semana.",
        ubicacion: "San Juan de Lurigancho, Lima",
        fecha: "Todos los martes y jueves, 4:00 p. m.",
        image: "assets/images/volunteering_1.png",
        vacantes: 12,
      ),
      Volunteering(
        id: 4,
        titulo: "Campaña de abrigo en la sierra",
        descripcion:
            "Clasificación y empaquetado de ropa de abrigo y frazadas que serán enviadas a comunidades altoandinas.",
        ubicacion: "Cercado de Lima",
        fecha: "29 de noviembre, 10:00 a. m.",
        image: "assets/images/volunteering_2.png",
        vacantes: 30,
      ),
      Volunteering(
        id: 5,
        titulo: "Acompañamiento a adultos mayores",
        descripcion:
            "Visitas y actividades recreativas en un albergue para adultos mayores: conversación, juegos y talleres de manualidades.",
        ubicacion: "Magdalena del Mar, Lima",
        fecha: "6 de diciembre, 3:00 p. m.",
        image: "assets/images/volunteering_1.png",
        vacantes: 15,
      ),
      Volunteering(
        id: 6,
        titulo: "Rescate y cuidado de animales",
        descripcion:
            "Apoyo en limpieza, alimentación y paseo de perros rescatados en un refugio. Se capacita a los voluntarios nuevos.",
        ubicacion: "Ate, Lima",
        fecha: "13 de diciembre, 9:00 a. m.",
        image: "assets/images/volunteering_2.png",
        vacantes: 10,
      ),
    ];
  }

}