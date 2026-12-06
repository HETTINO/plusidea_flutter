import '../../../../core/network/api_service.dart';
import '../../domain/entities/locacion.dart';
import '../../domain/repositories/locacion_repository.dart';

class LocacionRepositoryImpl implements LocacionRepository {
  LocacionRepositoryImpl(this._api);
  final ApiService _api;

  Locacion _fromJson(Map<String, dynamic> j) => Locacion(
      id: j['id'] as int,
      nombre: j['nombre'] as String,
      direccion: (j['direccion'] ?? '') as String);

  @override
  Future<List<Locacion>> getAll() async {
    final d = await _api.request('GET', '/rest/v1/locaciones',
        query: {'select': '*', 'order': 'nombre.asc'}) as List;
    return d.map((j) => _fromJson(j as Map<String, dynamic>)).toList();
  }

  @override
  Future<Locacion> crear(String nombre, String direccion) async {
    final d = await _api.request('POST', '/rest/v1/locaciones',
        data: {'nombre': nombre, 'direccion': direccion},
        headers: {'Prefer': 'return=representation'}) as List;
    return _fromJson(d.first as Map<String, dynamic>);
  }
}
