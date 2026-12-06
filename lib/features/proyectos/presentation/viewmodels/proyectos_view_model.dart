import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/view_state.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/entities/tipo_contenido.dart';
import '../../domain/repositories/proyecto_repository.dart';

/// Lista de proyectos. Siempre se consulta al servicio remoto; la búsqueda
/// y el filtro por tipo solo cambian lo que se muestra de lo ya consultado.
class ProyectosViewModel extends ChangeNotifier {
  ProyectosViewModel(this._repo);
  final ProyectoRepository _repo;

  ViewState _estado = ViewState.cargando;
  List<Proyecto> _items = const [];
  String _error = '';
  TipoContenido? _filtro;
  String _busqueda = '';

  ViewState get estado => _estado;
  List<Proyecto> get items => _items;
  String get error => _error;
  TipoContenido? get filtro => _filtro;
  String get busqueda => _busqueda;

  /// Proyectos que se muestran según el tipo elegido y el texto buscado.
  List<Proyecto> get filtrados {
    final texto = _busqueda.trim().toLowerCase();
    return _items.where((p) {
      if (_filtro != null && p.tipo != _filtro) return false;
      if (texto.isEmpty) return true;
      return p.titulo.toLowerCase().contains(texto) ||
          p.empresaNombre.toLowerCase().contains(texto) ||
          p.locacionNombre.toLowerCase().contains(texto);
    }).toList();
  }

  void filtrar(TipoContenido? tipo) {
    _filtro = tipo;
    notifyListeners();
  }

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  /// Con [mostrarCarga] en false se vuelve a consultar al servicio sin
  /// mostrar el indicador de carga (por ejemplo, al volver del detalle).
  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = ViewState.cargando;
      notifyListeners();
    }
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
}
