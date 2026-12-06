import '../../../core/errors/app_exception.dart';
import '../../empresas/domain/repositories/empresa_repository.dart';
import '../../locaciones/domain/repositories/locacion_repository.dart';
import 'entities/proyecto.dart';

/// Reglas de negocio de un proyecto, compartidas por los casos de uso
/// CrearProyecto y ActualizarProyecto.

/// true si el texto no está vacío.
bool hayTexto(String? t) => (t ?? '').trim().isNotEmpty;

/// Fecha y hora en que empieza la grabación.
DateTime inicioDe(Proyecto p) =>
    DateTime(p.fecha.year, p.fecha.month, p.fecha.day)
        .add(Duration(minutes: p.horaInicio));

/// La grabación no puede empezar antes del minuto actual.
bool inicioEsPasado(Proyecto p) {
  final ahora = DateTime.now();
  final ahoraMin =
      DateTime(ahora.year, ahora.month, ahora.day, ahora.hour, ahora.minute);
  return inicioDe(p).isBefore(ahoraMin);
}

/// Lanza AppException si el proyecto no cumple las reglas.
/// [revisarPasado] se desactiva al editar un proyecto cuya fecha y hora no
/// cambiaron (así se puede corregir otro dato de una grabación ya pasada).
void validarProyecto(
  Proyecto p, {
  required bool revisarPasado,
  required bool empresaNueva,
  required bool locacionNueva,
}) {
  if (p.titulo.trim().isEmpty) {
    throw const AppException('El título es obligatorio.');
  }
  if (p.pagoAcordado <= 0) {
    throw const AppException('El pago acordado debe ser mayor a 0.');
  }
  if (revisarPasado && inicioEsPasado(p)) {
    throw const AppException(
        'La fecha y la hora de la grabación no pueden estar en el pasado.');
  }
  if (!empresaNueva && p.empresaId == 0) {
    throw const AppException('Elige una empresa o escribe una nueva.');
  }
  if (!locacionNueva && p.locacionId == 0) {
    throw const AppException('Elige una locación o escribe una nueva.');
  }
}

/// Si el usuario escribió una empresa o locación nueva, la crea y devuelve el
/// proyecto con los ids ya asignados.
Future<Proyecto> conMaestrasResueltas({
  required Proyecto proyecto,
  required EmpresaRepository empresas,
  required LocacionRepository locaciones,
  String? nuevaEmpresa,
  String? nuevaLocacion,
  String nuevaDireccion = '',
}) async {
  var empresaId = proyecto.empresaId;
  var locacionId = proyecto.locacionId;
  if (hayTexto(nuevaEmpresa)) {
    empresaId = (await empresas.crear(nuevaEmpresa!.trim())).id;
  }
  if (hayTexto(nuevaLocacion)) {
    locacionId =
        (await locaciones.crear(nuevaLocacion!.trim(), nuevaDireccion.trim()))
            .id;
  }
  return proyecto.copyWith(empresaId: empresaId, locacionId: locacionId);
}
