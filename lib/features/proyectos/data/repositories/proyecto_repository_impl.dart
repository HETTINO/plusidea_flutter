import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/entities/tipo_contenido.dart';
import '../../domain/repositories/proyecto_repository.dart';

class ProyectoRepositoryImpl implements ProyectoRepository {
  ProyectoRepositoryImpl(this._api);
  final ApiService _api;

  static const _select = '*,empresas(nombre),locaciones(nombre)';

  Proyecto _fromJson(Map<String, dynamic> j) => Proyecto(
        id: j['id'] as int,
        titulo: j['titulo'] as String,
        tipo: TipoContenido.desdeCodigo(j['tipo_contenido'] as String),
        empresaId: j['empresa_id'] as int,
        empresaNombre: ((j['empresas'] as Map?)?['nombre'] ?? '') as String,
        locacionId: j['locacion_id'] as int,
        locacionNombre: ((j['locaciones'] as Map?)?['nombre'] ?? '') as String,
        guion: (j['guion'] ?? '') as String,
        materiales: (j['materiales'] ?? '') as String,
        tiempoEstimado: (j['tiempo_estimado'] ?? '') as String,
        outfit: (j['outfit'] ?? '') as String,
        pagoAcordado: (j['pago_acordado'] as num).toDouble(),
        enlaceInspiracion: (j['enlace_inspiracion'] ?? '') as String,
        fecha: DateTime.parse(j['fecha_grabacion'] as String),
        horaInicio: j['hora_inicio'] as int,
      );

  Map<String, dynamic> _toJson(Proyecto p) => {
        'titulo': p.titulo,
        'tipo_contenido': p.tipo.codigo,
        'empresa_id': p.empresaId,
        'locacion_id': p.locacionId,
        'guion': p.guion,
        'materiales': p.materiales,
        'tiempo_estimado': p.tiempoEstimado,
        'outfit': p.outfit,
        'pago_acordado': p.pagoAcordado,
        'enlace_inspiracion': p.enlaceInspiracion,
        'fecha_grabacion': p.fecha.toIso8601String().substring(0, 10),
        'hora_inicio': p.horaInicio,
      };

  @override
  Future<List<Proyecto>> getAll() async {
    final d = await _api.request('GET', '/rest/v1/proyectos', query: {
      'select': _select,
      'order': 'fecha_grabacion.asc,hora_inicio.asc',
    }) as List;
    return d.map((j) => _fromJson(j as Map<String, dynamic>)).toList();
  }

  @override
  Future<Proyecto> getById(int id) async {
    final d = await _api.request('GET', '/rest/v1/proyectos',
        query: {'id': 'eq.$id', 'select': _select}) as List;
    if (d.isEmpty) throw const AppException('Proyecto no encontrado.');
    return _fromJson(d.first as Map<String, dynamic>);
  }

  @override
  Future<Proyecto> crear(Proyecto p) async {
    final d = await _api.request('POST', '/rest/v1/proyectos',
        data: _toJson(p),
        headers: {'Prefer': 'return=representation'}) as List;
    final id = (d.first as Map<String, dynamic>)['id'] as int;
    return getById(id); // se vuelve a consultar al servidor
  }

  @override
  Future<Proyecto> actualizar(Proyecto p) async {
    final d = await _api.request('PATCH', '/rest/v1/proyectos',
        query: {'id': 'eq.${p.id}'},
        data: _toJson(p),
        headers: {'Prefer': 'return=representation'}) as List;
    if (d.isEmpty) throw const AppException('Proyecto no encontrado.');
    return getById(p.id); // se vuelve a consultar al servidor
  }

  @override
  Future<void> eliminar(int id) async {
    final d = await _api.request('DELETE', '/rest/v1/proyectos',
        query: {'id': 'eq.$id'},
        headers: {'Prefer': 'return=representation'}) as List;
    if (d.isEmpty) throw const AppException('El proyecto ya no existe.');
  }
}
