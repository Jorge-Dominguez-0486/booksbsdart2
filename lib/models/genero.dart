class Genero {
  final int id;
  final String nombreGenero;

  Genero({required this.id, required this.nombreGenero});

  factory Genero.fromMap(Map<String, dynamic> map) {
    return Genero(
      id: map['id'],
      nombreGenero: map['nombre_genero'],
    );
  }
}