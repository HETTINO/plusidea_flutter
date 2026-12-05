import '../../../../core/network/api_service.dart';
import '../../domain/entities/empresa.dart';
import '../../domain/repositories/empresa_repository.dart';

class EmpresaRepositoryImpl implements EmpresaRepository {
  EmpresaRepositoryImpl(this._api);
  final ApiService _api;

  Empresa _fromJson(Map<String, dynamic> j) =>
      Empresa(id: j['id'] as int, nombre: j['nombre'] as String);

  @override
  Future<List<Empresa>> getAll() async {
    final d = await _api.request('GET', '/rest/v1/empresas',
        query: {'select': '*', 'order': 'nombre.asc'}) as List;
    return d.map((j) => _fromJson(j as Map<String, dynamic>)).toList();
  }

  @override
  Future<Empresa> crear(String nombre) async {
    final d = await _api.request('POST', '/rest/v1/empresas',
        data: {'nombre': nombre},
        headers: {'Prefer': 'return=representation'}) as List;
    return _fromJson(d.first as Map<String, dynamic>);
  }
}
