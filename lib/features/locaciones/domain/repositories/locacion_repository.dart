import '../entities/locacion.dart';

abstract class LocacionRepository {
  Future<List<Locacion>> getAll();
  Future<Locacion> crear(String nombre, String direccion);
}