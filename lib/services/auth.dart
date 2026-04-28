import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'db.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  AppUser? _current;
  AppUser? get current => _current;
  bool get isLoggedIn => _current != null;

  Future<bool> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return false;
    _current = await DB.instance.getUser(userId);
    return _current != null;
  }

  Future<String?> login(String email, String password) async {
    final user = await DB.instance.loginUser(email, password);
    if (user == null) return 'Email ou mot de passe incorrect';
    _current = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', user.id!);
    return null; // null = success
  }

  Future<String?> register(AppUser user) async {
    if (await DB.instance.emailExists(user.email)) {
      return 'Cet email est déjà utilisé';
    }
    final id = await DB.instance.registerUser(user);
    _current = user.copyWith(id: id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', id);
    return null;
  }

  Future<void> updateProfile(AppUser updated) async {
    await DB.instance.updateUser(updated);
    _current = updated;
  }

  Future<void> logout() async {
    _current = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
  }
}
