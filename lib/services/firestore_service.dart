import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> userDoc() {
    return _db.collection('users').doc(_uid);
  }

  Future<void> ensureUserProfile() async {
    final ref = userDoc();
    final snap = await ref.get();

    if (!snap.exists) {
      final email = FirebaseAuth.instance.currentUser?.email ?? "";
      await ref.set({
        "email": email,
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }
}
