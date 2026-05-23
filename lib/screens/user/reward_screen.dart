import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("rewards")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final rewards = snapshot.data!.docs;

          if (rewards.isEmpty) {
            return const Center(
              child: Text("No Rewards Found 🎁"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: rewards.length,

            itemBuilder: (context, index) {

              final reward = rewards[index];

              final data =
                  reward.data() as Map<String, dynamic>;

              String title =
                  data["title"] ?? "";

              String description =
                  data["description"] ?? "";

              int points =
                  data["points"] ?? 0;

              String rewardId = reward.id;

              return FutureBuilder<DocumentSnapshot>(

                future: FirebaseFirestore.instance
                    .collection("users")
                    .doc(uid)
                    .collection("redeemedRewards")
                    .doc(rewardId)
                    .get(),

                builder: (context, redeemedSnapshot) {

                  bool isLocked = false;

                  if (redeemedSnapshot.hasData &&
                      redeemedSnapshot.data!.exists) {

                    Timestamp oldTime =
                        redeemedSnapshot
                            .data!["redeemedAt"];

                    DateTime oldDate =
                        oldTime.toDate();

                    Duration difference =
                        DateTime.now()
                            .difference(oldDate);

                    // 🔒 24 HOURS LOCK
                    if (difference.inHours < 24) {
                      isLocked = true;
                    }
                  }

                  return Container(
                    margin:
                        const EdgeInsets.only(bottom: 15),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(25),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.05),

                          blurRadius: 10,

                          offset: const Offset(0, 5),
                        )
                      ],
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(18),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          // 🎁 TITLE
                          Row(
                            children: [

                              const Icon(
                                Icons.card_giftcard,
                                color: Colors.green,
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  title,

                                  style:
                                      const TextStyle(
                                    fontSize: 20,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 📝 DESCRIPTION
                          Text(
                            description,

                            style: const TextStyle(
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 15),

                          // ⭐ POINTS
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),

                            decoration: BoxDecoration(
                              color:
                                  Colors.green.shade50,

                              borderRadius:
                                  BorderRadius.circular(
                                      20),
                            ),

                            child: Row(
                              mainAxisSize:
                                  MainAxisSize.min,

                              children: [

                                const Icon(
                                  Icons.stars,
                                  color: Colors.amber,
                                  size: 18,
                                ),

                                const SizedBox(width: 5),

                                Text(
                                  "$points Points",

                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // 🎁 BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 50,

                            child: ElevatedButton(

                              style:
                                  ElevatedButton.styleFrom(
                                backgroundColor:
                                    isLocked
                                        ? Colors.grey
                                        : Colors.green,

                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius
                                          .circular(15),
                                ),
                              ),

                              onPressed: isLocked
                                  ? null
                                  : () async {

                                      final userRef =
                                          FirebaseFirestore
                                              .instance
                                              .collection(
                                                  "users")
                                              .doc(uid);

                                      final userDoc =
                                          await userRef
                                              .get();

                                      final userData =
                                          userDoc.data()
                                              as Map<
                                                  String,
                                                  dynamic>;

                                      int currentPoints =
                                          userData[
                                                  "points"] ??
                                              0;

                                      // ❌ NOT ENOUGH POINTS
                                      if (currentPoints <
                                          points) {

                                        ScaffoldMessenger.of(
                                                context)
                                            .showSnackBar(

                                          const SnackBar(
                                            backgroundColor:
                                                Colors.red,

                                            content: Text(
                                              "Not enough points ❌",
                                            ),
                                          ),
                                        );

                                        return;
                                      }

                                      // ⭐ MINUS POINTS
                                      await userRef.update({

                                        "points":
                                            FieldValue.increment(
                                                -points),
                                      });

                                      // 🎁 SAVE REWARD TIME
                                      await userRef
                                          .collection(
                                              "redeemedRewards")
                                          .doc(rewardId)
                                          .set({

                                        "title": title,

                                        "description":
                                            description,

                                        "points": points,

                                        "redeemedAt":
                                            Timestamp.now(),
                                      });

                                      ScaffoldMessenger.of(
                                              context)
                                          .showSnackBar(

                                        const SnackBar(
                                          backgroundColor:
                                              Colors.green,

                                          content: Text(
                                            "Reward Redeemed 🎁",
                                          ),
                                        ),
                                      );
                                    },

                              child: Text(

                                isLocked
                                    ? "Already Redeemed ⏰"
                                    : "REDEEM NOW 🎁",

                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}