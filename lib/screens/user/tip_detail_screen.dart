import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TipDetailScreen extends StatefulWidget {
  final String tipId;
  final String title;
  final String description;

  const TipDetailScreen({
    super.key,
    required this.tipId,
    required this.title,
    required this.description,
  });

  @override
  State<TipDetailScreen> createState() => _TipDetailScreenState();
}

class _TipDetailScreenState extends State<TipDetailScreen> {
  final TextEditingController commentController = TextEditingController();
  final uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> toggleLike() async {
    final ref = FirebaseFirestore.instance
        .collection("tips")
        .doc(widget.tipId)
        .collection("likes")
        .doc(uid);

    final doc = await ref.get();

    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({
        "uid": uid,
        "time": Timestamp.now(),
      });
    }
  }

  Future<void> addComment() async {
    if (commentController.text.trim().isEmpty) return;

    await FirebaseFirestore.instance
        .collection("tips")
        .doc(widget.tipId)
        .collection("comments")
        .add({
      "uid": uid,
      "email": FirebaseAuth.instance.currentUser?.email,
      "comment": commentController.text.trim(),
      "time": Timestamp.now(),
    });

    commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Eco Tip 🌿"),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 0,
      ),

      body: Column(
        children: [

          // 🌿 TIP CARD
          Padding(
            padding: const EdgeInsets.all(15),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.green, Colors.teal],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    widget.description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ❤️ LIKE SECTION
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("tips")
                        .doc(widget.tipId)
                        .collection("likes")
                        .snapshots(),
                    builder: (context, snapshot) {
                      final likes =
                          snapshot.data?.docs.length ?? 0;

                      final liked = snapshot.data?.docs
                              .any((e) => e.id == uid) ??
                          false;

                      return Row(
                        children: [
                          IconButton(
                            onPressed: toggleLike,
                            icon: Icon(
                              liked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            "$likes Likes",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 💬 COMMENT INPUT
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                        )
                      ],
                    ),
                    child: TextField(
                      controller: commentController,
                      decoration: const InputDecoration(
                        hintText: "Write comment...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.green,
                  child: IconButton(
                    onPressed: addComment,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 💬 COMMENTS LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("tips")
                  .doc(widget.tipId)
                  .collection("comments")
                  .orderBy("time", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final comments = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    final data =
                        comment.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.person,
                                    color: Colors.white,
                                    size: 18),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Text(
                                  data["comment"] ?? "",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 5),

                          Text(
                            data["email"] ?? "",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 🛠 ADMIN REPLIES
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("tips")
                                .doc(widget.tipId)
                                .collection("comments")
                                .doc(comment.id)
                                .collection("replies")
                                .orderBy("time")
                                .snapshots(),

                            builder: (context, snap) {
                              if (!snap.hasData) {
                                return const SizedBox();
                              }

                              final replies = snap.data!.docs;

                              return Column(
                                children: replies.map((r) {

                                  return Container(
                                    margin:
                                        const EdgeInsets.only(top: 6),
                                    padding:
                                        const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.green
                                          .withOpacity(0.1),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: const [
                                        Icon(
                                          Icons.admin_panel_settings,
                                          color: Colors.green,
                                          size: 18,
                                        ),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            "Admin replied",
                                            style: TextStyle(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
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
          ),
        ],
      ),
    );
  }
}