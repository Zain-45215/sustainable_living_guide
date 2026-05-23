import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'edit_reward_screen.dart';

class ManageRewardsScreen extends StatelessWidget {
  const ManageRewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Manage Rewards 🎁"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),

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
              final data = reward.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // 🎁 TITLE
                    Text(
                      data["title"],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // 📝 DESCRIPTION
                    Text(data["description"]),

                    const SizedBox(height: 10),

                    // ⭐ POINTS
                    Row(
                      children: [
                        const Icon(Icons.stars, color: Colors.amber),
                        const SizedBox(width: 5),
                        Text(
                          "${data["points"]} Points",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // ✏️ EDIT + 🗑 DELETE
                    Row(
                      children: [

                        // EDIT
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),

                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditRewardScreen(
                                    rewardId: reward.id,
                                    title: data["title"],
                                    description: data["description"],
                                    points: data["points"],
                                  ),
                                ),
                              );
                            },

                            icon: const Icon(Icons.edit),
                            label: const Text("Edit"),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // DELETE
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),

                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection("rewards")
                                  .doc(reward.id)
                                  .delete();

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text("Reward Deleted ❌"),
                                ),
                              );
                            },

                            icon: const Icon(Icons.delete),
                            label: const Text("Delete"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}