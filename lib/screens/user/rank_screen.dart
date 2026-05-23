import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RankScreen extends StatelessWidget {
  const RankScreen({super.key});

  String getRank(int points) {
    if (points >= 100) return "Gold 🥇";
    if (points >= 50) return "Silver 🥈";
    return "Bronze 🥉";
  }

  Color getColor(int index) {
    if (index == 0) return Colors.amber;
    if (index == 1) return Colors.grey;
    if (index == 2) return Colors.brown;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      body: Column(
        children: [

          // 🌟 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),

            child: const Column(
              children: [
                Icon(Icons.emoji_events,
                    color: Colors.white, size: 45),

                SizedBox(height: 8),

                Text(
                  "Leaderboard 🏆",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .orderBy("points", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return {
                    "name": data["name"] ?? "No Name",
                    "points": data["points"] ?? 0,
                    "status": data["status"] ?? "active",
                  };
                }).where((u) => u["status"] != "blocked").toList();

                // 🏆 TOP 3 PODIUM
                final top3 = users.take(3).toList();

                return ListView(
                  padding: const EdgeInsets.all(15),
                  children: [

                    // 🥇 PODIUM UI
                    if (top3.length >= 3)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [

                          _podiumCard(top3[1], 2, Icons.looks_two),
                          _podiumCard(top3[0], 1, Icons.looks_one),
                          _podiumCard(top3[2], 3, Icons.looks_3),
                        ],
                      ),

                    const SizedBox(height: 20),

                    // 📊 FULL LIST
                    ...users.asMap().entries.map((entry) {
                      int index = entry.key;
                      final user = entry.value;
                      int points = user["points"];

                      bool isTop1 = index == 0;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        margin: const EdgeInsets.only(bottom: 12),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),

                          boxShadow: [
                            BoxShadow(
                              color: isTop1
                                  ? Colors.amber.withOpacity(0.4)
                                  : Colors.black12,
                              blurRadius: isTop1 ? 15 : 6,
                            )
                          ],
                        ),

                        child: ListTile(
                          contentPadding: const EdgeInsets.all(15),

                          leading: CircleAvatar(
                            backgroundColor: getColor(index),
                            child: Text(
                              "#${index + 1}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),

                          title: Row(
                            children: [
                              Text(
                                user["name"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),

                              if (isTop1)
                                const Icon(Icons.emoji_events,
                                    color: Colors.amber),
                            ],
                          ),

                          subtitle: Text("⭐ $points Points"),

                          trailing: Icon(
                            Icons.emoji_events,
                            color: getColor(index),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🏆 PODIUM WIDGET
  Widget _podiumCard(Map user, int rank, IconData icon) {
    return Column(
      children: [

        Icon(icon, color: getColor(rank - 1), size: 35),

        const SizedBox(height: 5),

        CircleAvatar(
          radius: rank == 1 ? 30 : 25,
          backgroundColor: getColor(rank - 1),
          child: Text(
            user["name"][0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          user["name"],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        Text("⭐ ${user["points"]}"),
      ],
    );
  }
}