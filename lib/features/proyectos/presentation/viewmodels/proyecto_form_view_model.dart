import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../../empresas/domain/entities/empresa.dart';
import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/entities/locacion.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/repositories/proyecto_repository.dart';
import '../../domain/usecases/actualizar_proyecto.dart';
import '../../domain/usecases/crear_proyecto.dart';

/// Formulario de proyecto, para crear uno nuevo o para editar uno existente
/// (cuando se indica [idEdicion]). Carga las maestras (empresas y locaciones)
/// y, al editar, el proyecto original; guarda con el caso de uso que
/// corresponda.
class ProyectoFormViewModel extends ChangeNotifier {
  ProyectoFormViewModel(
    this._empresas,
    this._locaciones,
    this._proyectos,
    this._crearProyecto,
    this._actualizarProyecto, {
    this.idEdicion,
  });
  final EmpresaRepository _empresas;
  final LocacionRepository _locaciones;
  final ProyectoRepository _proyectos;
  final CrearProyecto _crearProyecto;
  final ActualizarProyecto _actualizarProyecto;

  /// Id del proyecto que se edita; null si se está creando uno nuevo.
  final int? idEdicion;

  ViewState _estado = ViewState.cargando; // carga de maestras (y proyecto)
  List<Empresa> _listaEmpresas = const [];
  List<Locacion> _listaLocaciones = const [];
  Proyecto? _original;
  String _error = '';
  bool _guardando = false;
  String? _errorGuardar;

  bool get esEdicion => idEdicion != null;
  ViewState get estado => _estado;
  List<Empresa> get empresas => _listaEmpresas;
  List<Locacion> get locaciones => _listaLocaciones;

  /// Proyecto tal como estaba antes de editarlo (null al crear).
  Proyecto? get original => _original;
  String get error => _error;
  bool get guardando => _guardando;
  String? get errorGuardar => _errorGuardar;

  Future<void> cargarMaestras() async {
    _estado = ViewState.cargando;
    notifyListeners();
    try {
      _listaEmpresas = await _empresas.getAll();
      _listaLocaciones = await _locaciones.getAll();
      if (idEdicion != null) {
        _original = await _proyectos.getById(idEdicion!);
      }
      // Aunque no haya empresas o locaciones se puede crear una desde el
      // formulario, por eso nunca es "vacío".
      _estado = ViewState.datos;
    } on AppException catch (e) {
      _error = e.message;
      _estado = ViewState.error;
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _estado = ViewState.error;
    }
    notifyListeners();
  }

  /// Devuelve el proyecto guardado, o null si hubo un error (ver errorGuardar).
  Future<Proyecto?> guardar({
    required Proyecto proyecto,
    String? nuevaEmpresa,
    String? nuevaLocacion,
    String nuevaDireccion = '',
  }) async {
    _guardando = true;
    _errorGuardar = null;
    notifyListeners();
    try {
      final original = _original;
      if (original == null) {
        return await _crearProyecto(
          proyecto: proyecto,
          nuevaEmpresa: nuevaEmpresa,
          nuevaLocacion: nuevaLocacion,
          nuevaDireccion: nuevaDireccion,
        );
      }
      return await _actualizarProyecto(
        proyecto: proyecto,
        original: original,
        nuevaEmpresa: nuevaEmpresa,
        nuevaLocacion: nuevaLocacion,
        nuevaDireccion: nuevaDireccion,
      );
    } on AppException catch (e) {
      _errorGuardar = e.message;
      return null;
    } catch (_) {
      _errorGuardar = 'Ocurrió un error inesperado.';
      return null;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
