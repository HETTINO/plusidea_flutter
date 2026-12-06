import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../entities/proyecto.dart';
import '../reglas_proyecto.dart';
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
    validarProyecto(
      proyecto,
      revisarPasado: true,
      empresaNueva: hayTexto(nuevaEmpresa),
      locacionNueva: hayTexto(nuevaLocacion),
    );
    final listo = await conMaestrasResueltas(
      proyecto: proyecto,
      empresas: _empresas,
      locaciones: _locaciones,
      nuevaEmpresa: nuevaEmpresa,
      nuevaLocacion: nuevaLocacion,
      nuevaDireccion: nuevaDireccion,
    );
    return _proyectos.crear(listo);
  }
}
