import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/repositories/proyecto_repository.dart';

/// Detalle de un proyecto (ruta con parámetro /proyectos/:id).
class ProyectoDetalleViewModel extends ChangeNotifier {
  ProyectoDetalleViewModel(this._repo, this.id);
  final ProyectoRepository _repo;
  final int id;

  ViewState _estado = ViewState.cargando;
  Proyecto? _proyecto;
  String _error = '';

  ViewState get estado => _estado;
  Proyecto? get proyecto => _proyecto;
  String get error => _error;

  Future<void> cargar() async {
    _estado = ViewState.cargando;
    notifyListeners();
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
}
