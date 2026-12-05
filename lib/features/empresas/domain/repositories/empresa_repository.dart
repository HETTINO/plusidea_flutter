import '../entities/empresa.dart';

abstract class EmpresaRepository {
  Future<List<Empresa>> getAll();
  Future<Empresa> crear(String nombre);
}