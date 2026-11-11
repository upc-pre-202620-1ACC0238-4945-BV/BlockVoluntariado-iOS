

class Volunteering {

  final int id;
  final String titulo;
  final String descripcion;
  final String ubicacion;
  final String? fecha; // fecha null es no publicada
  final String image;
  final int vacantes;

  const new(
    {
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.ubicacion,
    required this.fecha, 
    required this.image,
    required this.vacantes,
    }
  );

}