abstract interface class AuthRepository {
  Future<String> signIn(String user, String password);
  Future<void> signOut();
}
