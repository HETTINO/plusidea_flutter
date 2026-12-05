abstract class AuthRepository {
  /// Registra al usuario y deja la sesión iniciada.
  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();

  /// Devuelve true si hay una sesión guardada válida.
  Future<bool> restoreSession();
}