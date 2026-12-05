import '../entities/proyecto.dart';

abstract class ProyectoRepository {
  Future<List<Proyecto>> getAll();
  Future<Proyecto> getById(int id);
  Future<Proyecto> crear(Proyecto p);
}