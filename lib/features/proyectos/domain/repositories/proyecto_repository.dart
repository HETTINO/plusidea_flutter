import '../entities/proyecto.dart';

abstract class ProyectoRepository {
  Future<List<Proyecto>> getAll();
  Future<Proyecto> getById(int id);
  Future<Proyecto> crear(Proyecto p);

  /// Modifica un proyecto existente (se identifica por [Proyecto.id]).
  Future<Proyecto> actualizar(Proyecto p);

  /// Elimina un proyecto. Lanza AppException si ya no existe.
  Future<void> eliminar(int id);
}
