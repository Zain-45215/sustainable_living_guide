import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminLikesScreen extends StatelessWidget {
  const AdminLikesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("All Likes ❤️"),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 0,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("tips").snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tips = snapshot.data!.docs;

          if (tips.isEmpty) {
            return const Center(
              child: Text("No Tips Found 🌿"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tips.length,

            itemBuilder: (context, index) {
              final tip = tips[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 15),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),

                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),

                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),

                  collapsedIconColor: Colors.green,
                  iconColor: Colors.green,

                  title: Text(
                    tip["title"] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  children: [

                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("tips")
                          .doc(tip.id)
                          .collection("likes")
                          .snapshots(),

                      builder: (context, snap) {

                        if (!snap.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          );
                        }

                        final likes = snap.data!.docs;

                        return Padding(
                          padding: const EdgeInsets.all(15),

                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),

                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00C853),
                                  Color(0xFF1DE9B6),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: Column(
                              children: [

                                const Icon(
                                  Icons.favorite,
                                  color: Colors.white,
                                  size: 35,
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  "${likes.length}",
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                const Text(
                                  "Total Likes",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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