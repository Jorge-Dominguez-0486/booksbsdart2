class Autor {
  final int id;
  final String nombreAutor;
  final String? foto;

  Autor({required this.id, required this.nombreAutor, this.foto});

  factory Autor.fromMap(Map<String, dynamic> map) {
    return Autor(
      id: map['id'],
      nombreAutor: map['nombre_autor'],
      foto: map['foto'],
    );
  }
}