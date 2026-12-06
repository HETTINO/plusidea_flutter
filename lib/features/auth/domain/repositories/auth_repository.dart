abstract class AuthRepository {
  /// Registra al usuario. Si Supabase exige confirmar el correo, lanza una
  /// AppException con needsConfirmation = true.
  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();

  /// Devuelve true si hay una sesión guardada válida.
  Future<bool> restoreSession();

  /// Emite cuando la sesión ya no se puede renovar y hay que volver al login.
  Stream<void> get sesionExpirada;
}
