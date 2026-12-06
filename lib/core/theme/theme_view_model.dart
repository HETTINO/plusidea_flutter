import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda solo una preferencia no crítica (tema claro/oscuro) en
/// shared_preferences. Los tokens NO van aquí.
class ThemeViewModel extends ChangeNotifier {
  static const _clave = 'tema_oscuro';

  ThemeMode _modo = ThemeMode.light;
  ThemeMode get modo => _modo;
  bool get oscuro => _modo == ThemeMode.dark;

  Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      _modo = (p.getBool(_clave) ?? false) ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (_) {
      // Si falla la lectura se queda el tema claro.
    }
  }

  Future<void> alternar() async {
    _modo = oscuro ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_clave, oscuro);
    } catch (_) {
      // No es crítico si no se puede guardar.
    }
  }
}
