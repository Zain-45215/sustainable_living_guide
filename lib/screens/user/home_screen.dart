import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF7),

      body: StreamBuilder<DocumentSnapshot>(

        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .snapshots(),

        builder: (context, userSnapshot) {

          if (!userSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final userData =
              userSnapshot.data!.data()
                  as Map<String, dynamic>;

          int points =
              userData["points"] ?? 0;

          int streak =
              userData["streak"] ?? 0;

          // 🏆 RANK STREAM
          return StreamBuilder<QuerySnapshot>(

            stream: FirebaseFirestore.instance
                .collection("users")
                .orderBy(
                  "points",
                  descending: true,
                )
                .snapshots(),

            builder: (context, rankSnapshot) {

              if (!rankSnapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final users =
                  rankSnapshot.data!.docs;

              int rank = 0;

              for (int i = 0;
                  i < users.length;
                  i++) {

                if (users[i].id == uid) {
                  rank = i + 1;
                  break;
                }
              }

              return SingleChildScrollView(

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      const SizedBox(height: 10),

                      // 🌿 TOP CARD
                      Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(22),

                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(
                                  25),

                          gradient:
                              const LinearGradient(
                            colors: [
                              Color(0xFF00C853),
                              Color(0xFF1DE9B6),
                            ],
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.green
                                  .withOpacity(0.3),

                              blurRadius: 12,
                              offset:
                                  const Offset(0, 5),
                            ),
                          ],
                        ),

                        child: const Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(
                              "Hello Eco Warrior 👋",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              "Make Earth Better Today 🌍",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // 📊 STATS
                      Row(
                        children: [

                          Expanded(
                            child: statCard(
                              "Eco Points",
                              "$points",
                              Icons.stars,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: statCard(
                              "Your Rank",
                              "#$rank",
                              Icons.emoji_events,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // 🔥 STREAK CARD
                      Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(18),

                        decoration: BoxDecoration(
                          color:
                              Colors.orange.shade50,

                          borderRadius:
                              BorderRadius.circular(
                                  20),

                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 5,
                            ),
                          ],
                        ),

                        child: Row(
                          children: [

                            const Icon(
                              Icons
                                  .local_fire_department,
                              color: Colors.orange,
                              size: 38,
                            ),

                            const SizedBox(width: 14),

                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                const Text(
                                  "Daily Streak 🔥",
                                  style: TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,

                                    fontSize: 18,
                                  ),
                                ),

                                const SizedBox(
                                    height: 4),

                                Text(
                                  "$streak Day Streak",
                                  style:
                                      const TextStyle(
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 🌱 MOTIVATION CARD
                      Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(
                                  20),

                          color: Colors.white,

                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                            ),
                          ],
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            const Row(
                              children: [

                                Icon(
                                  Icons.eco,
                                  color: Colors.green,
                                ),

                                SizedBox(width: 8),

                                Text(
                                  "Eco Motivation 🌿",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Text(
                              "Every small eco-friendly action makes our planet cleaner and greener for the future 🌍",
                              style: TextStyle(
                                color:
                                    Colors.grey.shade700,
                                height: 1.5,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 🌟 CARD
  Widget statCard(
    String title,
    String value,
    IconData icon,
  ) {

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
          )
        ],
      ),

      child: Column(
        children: [

          Icon(
            icon,
            color: Colors.green,
            size: 30,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(title),
        ],
      ),
    );
  }
}