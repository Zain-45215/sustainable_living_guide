import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🚀 REGISTER USER (UPDATED)
  Future<User?> registerUser({
    required String email,
    required String password,
    required String name,
  }) async {

    try {

      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set({

          'uid': user.uid,
          'name': name,
          'email': email,

          // 👇 ROLE SYSTEM
          'role': 'user',

          // 🏆 POINT SYSTEM START
          'points': 0,

          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return user;

    } on FirebaseAuthException catch (e) {

      print("REGISTER ERROR: ${e.message}");
      return null;

    } catch (e) {

      print("UNKNOWN ERROR: $e");
      return null;
    }
  }

  // 🔐 LOGIN USER (WITH ROLE RETURN)
  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {

    try {

      UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user == null) return null;

      // 🔥 GET USER DATA (ROLE + POINTS)
      DocumentSnapshot userDoc =
          await _firestore
              .collection('users')
              .doc(user.uid)
              .get();

      if (!userDoc.exists) return null;

      return {
        'user': user,
        'role': userDoc['role'],
        'points': userDoc['points'] ?? 0,
        'name': userDoc['name'],
      };

    } on FirebaseAuthException catch (e) {

      print("LOGIN ERROR: ${e.message}");
      return null;

    } catch (e) {

      print("UNKNOWN ERROR: $e");
      return null;
    }
  }

  // 🚪 LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  // 🏆 ADD POINTS
  Future<void> addPoints({
    required String userId,
    required int points,
  }) async {

    final docRef =
        _firestore.collection('users').doc(userId);

    final snapshot = await docRef.get();

    if (snapshot.exists) {

      int current = snapshot['points'] ?? 0;

      await docRef.update({
        'points': current + points,
      });

    }
  }

  // 📉 REMOVE POINTS (optional)
  Future<void> removePoints({
    required String userId,
    required int points,
  }) async {

    final docRef =
        _firestore.collection('users').doc(userId);

    final snapshot = await docRef.get();

    if (snapshot.exists) {

      int current = snapshot['points'] ?? 0;

      await docRef.update({
        'points': current - points,
      });

    }
  }
}