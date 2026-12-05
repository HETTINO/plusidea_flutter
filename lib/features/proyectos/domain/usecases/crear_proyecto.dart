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
    if (proyecto.pagoAcordado < 0) {
      throw const AppException('El pago no puede ser negativo.');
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
}
