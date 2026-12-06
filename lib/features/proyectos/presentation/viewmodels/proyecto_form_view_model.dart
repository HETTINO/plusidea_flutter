import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../../empresas/domain/entities/empresa.dart';
import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/entities/locacion.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/usecases/crear_proyecto.dart';

/// Formulario de nuevo proyecto: carga las maestras (empresas y locaciones)
/// y registra el proyecto con el caso de uso CrearProyecto.
class ProyectoFormViewModel extends ChangeNotifier {
  ProyectoFormViewModel(this._empresas, this._locaciones, this._crearProyecto);
  final EmpresaRepository _empresas;
  final LocacionRepository _locaciones;
  final CrearProyecto _crearProyecto;

  ViewState _estado = ViewState.cargando; // carga de empresas y locaciones
  List<Empresa> _listaEmpresas = const [];
  List<Locacion> _listaLocaciones = const [];
  String _error = '';
  bool _guardando = false;
  String? _errorGuardar;

  ViewState get estado => _estado;
  List<Empresa> get empresas => _listaEmpresas;
  List<Locacion> get locaciones => _listaLocaciones;
  String get error => _error;
  bool get guardando => _guardando;
  String? get errorGuardar => _errorGuardar;

  Future<void> cargarMaestras() async {
    _estado = ViewState.cargando;
    notifyListeners();
    try {
      _listaEmpresas = await _empresas.getAll();
      _listaLocaciones = await _locaciones.getAll();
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

  /// Devuelve el proyecto creado, o null si hubo un error (ver errorGuardar).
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
      return await _crearProyecto(
        proyecto: proyecto,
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
