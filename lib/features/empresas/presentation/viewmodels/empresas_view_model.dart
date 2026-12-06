import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../domain/entities/empresa.dart';
import '../../domain/repositories/empresa_repository.dart';

class EmpresasViewModel extends ChangeNotifier {
  EmpresasViewModel(this._repo);
  final EmpresaRepository _repo;

  ViewState _estado = ViewState.cargando;
  List<Empresa> _items = const [];
  String _error = '';

  ViewState get estado => _estado;
  List<Empresa> get items => _items;
  String get error => _error;

  Future<void> cargar() async {
    _estado = ViewState.cargando;
    notifyListeners();
    try {
      _items = await _repo.getAll();
      _estado = _items.isEmpty ? ViewState.vacio : ViewState.datos;
    } on AppException catch (e) {
      _error = e.message;
      _estado = ViewState.error;
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _estado = ViewState.error;
    }
    notifyListeners();
  }

  /// Devuelve null si salió bien, o el mensaje de error.
  Future<String?> crear(String nombre) async {
    try {
      await _repo.crear(nombre);
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
    await cargar();
    return null;
  }
}
