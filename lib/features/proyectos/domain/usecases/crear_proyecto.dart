import '../../../../core/errors/app_exception.dart';
import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../entities/proyecto.dart';
import '../repositories/proyecto_repository.dart';

/// Regla de negocio: valida y, si el usuario escribió una empresa o locación
/// nueva, la crea antes de registrar el proyecto.
class CrearProyecto {
  CrearProyecto(this._proyectos, this._empresas, this._locaciones);
  final ProyectoRepository _proyectos;
  final EmpresaRepository _empresas;
  final LocacionRepository _locaciones;

  Future<Proyecto> call({
    required Proyecto proyecto,
    String? nuevaEmpresa,
    String? nuevaLocacion,
    String nuevaDireccion = '',
  }) async {
    final crearEmpresa = (nuevaEmpresa ?? '').trim().isNotEmpty;
    final crearLocacion = (nuevaLocacion ?? '').trim().isNotEmpty;

    if (proyecto.titulo.trim().isEmpty) {
      throw const AppException('El título es obligatorio.');
    }
    if (proyecto.pagoAcordado <= 0) {
      throw const AppException('El pago acordado debe ser mayor a 0.');
    }
    if (_esPasado(proyecto)) {
      throw const AppException(
          'La fecha y la hora de la grabación no pueden estar en el pasado.');
    }
    if (!crearEmpresa && proyecto.empresaId == 0) {
      throw const AppException('Elige una empresa o escribe una nueva.');
    }
    if (!crearLocacion && proyecto.locacionId == 0) {
      throw const AppException('Elige una locación o escribe una nueva.');
    }

    var empresaId = proyecto.empresaId;
    var locacionId = proyecto.locacionId;
    if (crearEmpresa) {
      empresaId = (await _empresas.crear(nuevaEmpresa!.trim())).id;
    }
    if (crearLocacion) {
      locacionId = (await _locaciones.crear(
              nuevaLocacion!.trim(), nuevaDireccion.trim()))
          .id;
    }
    return _proyectos
        .crear(proyecto.copyWith(empresaId: empresaId, locacionId: locacionId));
  }

  /// La grabación no puede empezar antes del minuto actual.
  bool _esPasado(Proyecto p) {
    final ahora = DateTime.now();
    final ahoraMin =
        DateTime(ahora.year, ahora.month, ahora.day, ahora.hour, ahora.minute);
    final inicio = DateTime(p.fecha.year, p.fecha.month, p.fecha.day)
        .add(Duration(minutes: p.horaInicio));
    return inicio.isBefore(ahoraMin);
  }
}
