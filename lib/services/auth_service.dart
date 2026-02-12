import 'package:firebase_auth/firebase_auth.dart';

/// Servicio de autenticación anónima.
///
/// El usuario no necesita crear cuenta. Se le asigna un UID
/// persistente para vincular sus scores.
class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;

  /// Usuario actual (null si no se ha autenticado).
  User? get currentUser => _auth.currentUser;

  /// UID del usuario actual.
  String? get uid => currentUser?.uid;

  /// Inicia sesión anónima. Si ya hay sesión, la reutiliza.
  Future<User> signInAnonymously() async {
    if (currentUser != null) return currentUser!;

    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }

  /// Actualiza el display name del usuario.
  Future<void> updateDisplayName(String name) async {
    await currentUser?.updateDisplayName(name);
  }
}
