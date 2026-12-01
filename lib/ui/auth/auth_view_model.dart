import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);
  final AuthRepository repository;

  String? token;
  bool busy = false;
  bool failed = false;
  bool get signedIn => token != null;

  Future<bool> signIn(String user, String password) async {
    busy = true;
    failed = false;
    notifyListeners();
    try {
      token = await repository.signIn(user, password);
      return true;
    } catch (_) {
      failed = true;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await repository.signOut();
    token = null;
    notifyListeners();
  }
}
