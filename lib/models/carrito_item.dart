import 'libro.dart';

class CarritoItem {
  final Libro libro;
  double get precio => libro.precio;

  CarritoItem({required this.libro});
}