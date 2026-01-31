import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // 🔐 HARD CODE ADMIN
  static const adminEmail = "admin@florist.com";
  static const adminPassword = "123456";

  bool isAdminLogin(String email, String password) {
    return email == adminEmail && password == adminPassword;
  }

  // 👤 CUSTOMER LOGIN
  Future<UserCredential> customerLogin(
      String email, String password) async {
    return await FirebaseAuth.instance
        .signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
