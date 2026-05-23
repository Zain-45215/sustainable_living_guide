import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> getUserRole() async {
    final user = _auth.currentUser;

    if (user == null) return "user";

    final doc =
        await _firestore.collection('users').doc(user.uid).get();

    if (doc.exists && doc.data() != null) {
      return doc['role'] ?? "user";
    }

    return "user";
  }
}