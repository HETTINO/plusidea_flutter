import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../entities/proyecto.dart';
import '../reglas_proyecto.dart';
import '../repositories/proyecto_repository.dart';

/// Regla de negocio: aplica las mismas validaciones que CrearProyecto, pero
/// la fecha y la hora solo se revisan si el usuario las cambió respecto al
/// proyecto [original]. Si escribió una empresa o locación nueva, la crea
/// antes de guardar los cambios.
class ActualizarProyecto {
  ActualizarProyecto(this._proyectos, this._empresas, this._locaciones);
  final ProyectoRepository _proyectos;
  final EmpresaRepository _empresas;
  final LocacionRepository _locaciones;

  Future<Proyecto> call({
    required Proyecto proyecto,
    required Proyecto original,
    String? nuevaEmpresa,
    String? nuevaLocacion,
    String nuevaDireccion = '',
  }) async {
    final cambioElInicio = inicioDe(proyecto) != inicioDe(original);
    validarProyecto(
      proyecto,
      revisarPasado: cambioElInicio,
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
    return _proyectos.actualizar(listo);
  }
}
