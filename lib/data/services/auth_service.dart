import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get userStream => _auth.authStateChanges();

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async{
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'An unknown authentication error occured');
    }
  }
  Future<UserCredential?> signUpWithEmailAndPassword(String email, String password) async{
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
      );
      return userCredential;
    } on FirebaseAuthException catch (e){
      throw Exception(e.message ?? 'An error occured during account registration');
    }
  }
  Future<void> signOut() async{
    await _auth.signOut();
  }
}