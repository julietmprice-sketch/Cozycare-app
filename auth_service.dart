import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum AccountType { parent, sitter, admin }

/// Wraps FirebaseAuth and keeps a matching `users/{uid}` Firestore doc
/// with the account type, since parents/sitters/admins need different
/// screens and permissions once signed in.
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required AccountType type,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'accountType': type.name,
      'createdAt': DateTime.now().toIso8601String(),
      'suspended': false,
    });
    // If signing up as a sitter, also create a sitters/{uid} profile doc,
    // starting unapproved until admin reviews it.
    if (type == AccountType.sitter) {
      await _db.collection('sitters').doc(cred.user!.uid).set({
        'name': name,
        'rate': 0,
        'rating': 0,
        'reviewCount': 0,
        'experienceLabel': '',
        'tags': [],
        'languages': '',
        'about': '',
        'photoUrl': '',
        'cprCertified': false,
        'backgroundChecked': false,
        'availableNow': false,
        'approved': false,
      });
    }
    return cred;
  }

  Future<UserCredential> login({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<AccountType?> getAccountType(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final raw = doc.data()?['accountType'];
    return AccountType.values.firstWhere((t) => t.name == raw, orElse: () => AccountType.parent);
  }
}
