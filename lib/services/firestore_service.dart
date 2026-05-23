import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  // 🌿 TIPS
  Future<void> addTip({
    required String title,
    required String description,
  }) async {

    await firestore.collection('tips').add({

      'title': title,
      'description': description,

      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>>
      getTips() {

    return firestore
        .collection('tips')
        .orderBy('createdAt',
            descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return {
          'id': doc.id,
          'title':
              doc.data()['title'] ?? '',
          'description':
              doc.data()['description'] ?? '',
        };

      }).toList();
    });
  }

  Future<void> deleteTip(String id) async {

    await firestore
        .collection('tips')
        .doc(id)
        .delete();
  }

  // 🌱 CHALLENGES
  Future<void> addChallenge({
    required String title,
    required String description,
    required int points,
  }) async {

    await firestore
        .collection('challenges')
        .add({

      'title': title,
      'description': description,
      'points': points,

      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>>
      getChallenges() {

    return firestore
        .collection('challenges')
        .orderBy('createdAt',
            descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return {
          'id': doc.id,
          'title':
              doc.data()['title'] ?? '',
          'description':
              doc.data()['description'] ?? '',
          'points':
              doc.data()['points'] ?? 0,
        };

      }).toList();
    });
  }

  Future<void> deleteChallenge(
      String id) async {

    await firestore
        .collection('challenges')
        .doc(id)
        .delete();
  }

  // 🏆 UPDATE USER POINTS
  Future<void> updatePoints({
    required String userId,
    required int points,
  }) async {

    final docRef = firestore
        .collection('user_points')
        .doc(userId);

    final snapshot =
        await docRef.get();

    if (snapshot.exists) {

      int current =
          snapshot.data()?['points'] ?? 0;

      await docRef.update({
        'points': current + points,
      });

    } else {

      await docRef.set({
        'points': points,
      });
    }
  }

  // 🏆 LEADERBOARD
  Stream<List<Map<String, dynamic>>>
      getLeaderboard() {

    return firestore
        .collection('user_points')
        .orderBy('points',
            descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return {
          'userId': doc.id,
          'points':
              doc.data()['points'] ?? 0,
        };

      }).toList();
    });
  }

  // ✅ COMPLETE CHALLENGE
  Future<void> completeChallenge({
    required String userId,
    required String challengeId,
    required int points,
  }) async {

    final completedRef = firestore
        .collection(
            'completed_challenges')
        .doc('${userId}_$challengeId');

    final snapshot =
        await completedRef.get();

    // ❌ ALREADY COMPLETED
    if (snapshot.exists) {
      return;
    }

    // ✅ SAVE COMPLETE
    await completedRef.set({

      'userId': userId,
      'challengeId': challengeId,

      'completedAt':
          FieldValue.serverTimestamp(),
    });

    // 🏆 ADD POINTS
    await updatePoints(
      userId: userId,
      points: points,
    );
  }

  // 👤 USER POINTS
  Stream<int> getUserPoints(
      String userId) {

    return firestore
        .collection('user_points')
        .doc(userId)
        .snapshots()
        .map((snapshot) {

      if (snapshot.exists) {

        return snapshot
                .data()?['points'] ??
            0;
      }

      return 0;
    });
  }

  // 🎁 ADD REWARD
  Future<void> addReward({
    required String title,
    required String description,
    required int points,
  }) async {

    await firestore
        .collection('rewards')
        .add({

      'title': title,
      'description': description,
      'points': points,

      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }

  // 🎁 GET REWARDS
  Stream<List<Map<String, dynamic>>>
      getRewards() {

    return firestore
        .collection('rewards')
        .orderBy('createdAt',
            descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return {
          'id': doc.id,
          'title': doc['title'],
          'description':
              doc['description'],
          'points': doc['points'],
        };

      }).toList();
    });
  }

  // 🎁 REDEEM REWARD
  Future<bool> redeemReward({
    required String userId,
    required String rewardId,
    required String title,
    required int rewardPoints,
  }) async {

    // 👤 USER DATA
    final userDoc = await firestore
        .collection('user_points')
        .doc(userId)
        .get();

    int currentPoints =
        userDoc.data()?['points'] ?? 0;

    // ❌ NOT ENOUGH POINTS
    if (currentPoints <
        rewardPoints) {

      return false;
    }

    // ➖ MINUS POINTS
    await updatePoints(
      userId: userId,
      points: -rewardPoints,
    );

    // 💾 SAVE REWARD
    await firestore
        .collection(
            'redeemed_rewards')
        .add({

      'userId': userId,
      'rewardId': rewardId,
      'title': title,
      'points': rewardPoints,

      'redeemedAt':
          FieldValue.serverTimestamp(),
    });

    return true;
  }

  // 👤 GET USER ID
  String getUserId() {

    return FirebaseAuth
        .instance
        .currentUser!
        .uid;
  }
}