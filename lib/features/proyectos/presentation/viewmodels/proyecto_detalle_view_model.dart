import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/repositories/proyecto_repository.dart';

/// Detalle de un proyecto (ruta con parámetro /proyectos/:id). Permite
/// eliminarlo; la edición se hace en el formulario.
class ProyectoDetalleViewModel extends ChangeNotifier {
  ProyectoDetalleViewModel(this._repo, this.id);
  final ProyectoRepository _repo;
  final int id;

  ViewState _estado = ViewState.cargando;
  Proyecto? _proyecto;
  String _error = '';
  bool _eliminando = false;

  ViewState get estado => _estado;
  Proyecto? get proyecto => _proyecto;
  String get error => _error;
  bool get eliminando => _eliminando;

  /// Con [mostrarCarga] en false se vuelve a consultar sin mostrar el
  /// indicador de carga (por ejemplo, al volver de editar).
  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = ViewState.cargando;
      notifyListeners();
    }
    try {
      _proyecto = await _repo.getById(id);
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

  /// Devuelve null si se eliminó, o el mensaje de error.
  Future<String?> eliminar() async {
    _eliminando = true;
    notifyListeners();
    try {
      await _repo.eliminar(id);
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    } finally {
      _eliminando = false;
      notifyListeners();
    }
  }
}
