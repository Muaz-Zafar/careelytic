import 'package:flutter/foundation.dart';
import 'auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._authService);

  final AuthService _authService;

  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  Future<bool> register(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      await _authService.register(email.trim(), password);
      _setLoading(false);
      return true;
    } on Exception catch (e) {
      _error = _prettyError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      await _authService.login(email.trim(), password);
      _setLoading(false);
      return true;
    } on Exception catch (e) {
      _error = _prettyError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  String _prettyError(String raw) {
    if (raw.contains('wrong-password') || raw.contains('INVALID_LOGIN_CREDENTIALS')) {
      return 'Incorrect email or password.';
    }
    if (raw.contains('email-already-in-use')) return 'Email already in use.';
    if (raw.contains('weak-password')) return 'Password is too weak.';
    if (raw.contains('invalid-email')) return 'Invalid email.';
    return 'Something went wrong. Try again.';
  }
}
