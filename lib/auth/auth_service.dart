import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Vrai si Firebase a démarré (Android). Sur les plateformes non
  // configurées (web, iOS, Windows), l'application reste sans compte.
  static bool enabled = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Récupérer l'utilisateur connecté.
  User? get currentUser => _auth.currentUser;

  // Observer les changements de connexion.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Inscription.

  // Inscription et création du profil Firestore.
  Future<UserCredential> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await createUserProfile(
      uid: credential.user!.uid,
      email: email.trim(),
      displayName: displayName.trim(),
    );

    return credential;
  }

  // Créer le profil de l'utilisateur dans Firestore.
  Future<void> createUserProfile({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'email': email,
      'displayName': displayName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Connexion.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Déconnexion.
  Future<void> logout() async {
    await _auth.signOut();
  }
}
