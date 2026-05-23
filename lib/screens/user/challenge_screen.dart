import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Eco Challenges 🌱"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),

      body: Column(
        children: [

          // 🔥 STREAK HEADER
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("users")
                .doc(uid)
                .snapshots(),

            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const SizedBox();
              }

              final data =
                  snapshot.data!.data()
                      as Map<String, dynamic>;

              int streak =
                  data["streak"] ?? 0;

              return Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.orange,
                      Colors.deepOrange,
                    ],
                  ),

                  borderRadius:
                      BorderRadius.circular(18),
                ),

                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [

                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.white,
                      size: 30,
                    ),

                    const SizedBox(width: 10),

                    Text(
                      "Current Streak: $streak 🔥",

                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight:
                            FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // 🌱 CHALLENGES
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("challenges")
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                final challenges =
                    snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(15),

                  itemCount: challenges.length,

                  itemBuilder: (context, index) {

                    final challenge =
                        challenges[index];

                    final data =
                        challenge.data()
                            as Map<String, dynamic>;

                    String title =
                        data["title"] ?? "";

                    String description =
                        data["description"] ?? "";

                    int points =
                        data["points"] ?? 0;

                    String challengeId =
                        challenge.id;

                    return FutureBuilder<DocumentSnapshot>(

                      future: FirebaseFirestore
                          .instance
                          .collection("users")
                          .doc(uid)
                          .collection(
                              "completedChallenges")
                          .doc(challengeId)
                          .get(),

                      builder:
                          (context, completeSnapshot) {

                        bool isLocked = false;

                        if (completeSnapshot
                                .hasData &&
                            completeSnapshot
                                .data!
                                .exists) {

                          Timestamp oldTime =
                              completeSnapshot
                                      .data![
                                  "completedAt"];

                          DateTime oldDate =
                              oldTime.toDate();

                          Duration difference =
                              DateTime.now()
                                  .difference(
                                      oldDate);

                          // 🔒 24 HOURS LOCK
                          if (difference.inHours <
                              24) {
                            isLocked = true;
                          }
                        }

                        return Container(
                          margin:
                              const EdgeInsets.only(
                                  bottom: 15),

                          padding:
                              const EdgeInsets.all(
                                  18),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius:
                                BorderRadius
                                    .circular(22),

                            boxShadow: const [
                              BoxShadow(
                                color:
                                    Colors.black12,
                                blurRadius: 8,
                              )
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              // 🌱 TITLE
                              Text(
                                title,

                                style:
                                    const TextStyle(
                                  fontSize: 20,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              const SizedBox(
                                  height: 10),

                              // 🌿 DESCRIPTION
                              Text(
                                description,

                                style:
                                    const TextStyle(
                                  height: 1.5,
                                  color:
                                      Colors.black87,
                                ),
                              ),

                              const SizedBox(
                                  height: 15),

                              // ⭐ POINTS
                              Row(
                                children: [

                                  const Icon(
                                    Icons.stars,
                                    color:
                                        Colors.amber,
                                  ),

                                  const SizedBox(
                                      width: 6),

                                  Text(
                                    "$points Points",

                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight
                                              .bold,

                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                  height: 20),

                              // ✅ BUTTON
                              SizedBox(
                                width:
                                    double.infinity,
                                height: 52,

                                child:
                                    ElevatedButton(

                                  style:
                                      ElevatedButton
                                          .styleFrom(
                                    backgroundColor:
                                        isLocked
                                            ? Colors
                                                .grey
                                            : Colors
                                                .green,

                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                                  15),
                                    ),
                                  ),

                                  onPressed:
                                      isLocked
                                          ? null
                                          : () async {

                                              try {

                                                DocumentReference
                                                    userRef =
                                                    FirebaseFirestore
                                                        .instance
                                                        .collection(
                                                            "users")
                                                        .doc(uid);

                                                DocumentSnapshot
                                                    userDoc =
                                                    await userRef
                                                        .get();

                                                Map<String,
                                                        dynamic>
                                                    userData =
                                                    userDoc.data()
                                                        as Map<String,
                                                            dynamic>;

                                                int currentStreak =
                                                    userData["streak"] ??
                                                        0;

                                                String lastDate =
                                                    userData["lastChallengeDate"] ??
                                                        "";

                                                String today =
                                                    DateTime.now()
                                                        .toString()
                                                        .split(" ")[0];

                                                DateTime
                                                    yesterday =
                                                    DateTime.now().subtract(
                                                        const Duration(days: 1));

                                                String yDate =
                                                    yesterday.toString().split(" ")[0];

                                                int newStreak =
                                                    1;

                                                if (lastDate ==
                                                    yDate) {
                                                  newStreak =
                                                      currentStreak +
                                                          1;
                                                }

                                                // ⭐ ADD POINTS
                                                await userRef
                                                    .update({

                                                  "points":
                                                      FieldValue.increment(points),

                                                  "streak":
                                                      newStreak,

                                                  "lastChallengeDate":
                                                      today,
                                                });

                                                // ✅ SAVE COMPLETE TIME
                                                await FirebaseFirestore
                                                    .instance
                                                    .collection(
                                                        "users")
                                                    .doc(uid)
                                                    .collection(
                                                        "completedChallenges")
                                                    .doc(challengeId)
                                                    .set({

                                                  "completedAt":
                                                      Timestamp.now(),
                                                });

                                                ScaffoldMessenger.of(
                                                        context)
                                                    .showSnackBar(

                                                  SnackBar(
                                                    backgroundColor:
                                                        Colors.green,

                                                    content:
                                                        Text(
                                                      "+$points Points | 🔥 Streak: $newStreak",
                                                    ),
                                                  ),
                                                );

                                              } catch (e) {

                                                ScaffoldMessenger.of(
                                                        context)
                                                    .showSnackBar(

                                                  SnackBar(
                                                    backgroundColor:
                                                        Colors.red,

                                                    content:
                                                        Text(
                                                      e.toString(),
                                                    ),
                                                  ),
                                                );
                                              }
                                            },

                                  child: Text(

                                    isLocked
                                        ? "Completed ⏰"
                                        : "DONE CHALLENGE ✅",

                                    style:
                                        const TextStyle(
                                      color:
                                          Colors.white,

                                      fontWeight:
                                          FontWeight
                                              .bold,

                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}