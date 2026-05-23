import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminCommentsScreen extends StatelessWidget {
  const AdminCommentsScreen({super.key});

  // 💬 ADMIN REPLY
  Future<void> replyToComment(
    String tipId,
    String commentId,
    String text,
  ) async {

    if (text.trim().isEmpty) return;

    await FirebaseFirestore.instance
        .collection("tips")
        .doc(tipId)
        .collection("comments")
        .doc(commentId)
        .collection("replies")
        .add({

      "text": text,
      "sender": "admin",
      "time": Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF3FFF6),

      appBar: AppBar(

        title:
            const Text("Admin Comments 💬"),

        centerTitle: true,

        elevation: 0,

        backgroundColor: Colors.green,
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection("tips")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final tips = snapshot.data!.docs;

          return ListView.builder(

            padding:
                const EdgeInsets.all(12),

            itemCount: tips.length,

            itemBuilder: (context, index) {

              final tip = tips[index];

              return Container(

                margin:
                    const EdgeInsets.only(
                        bottom: 15),

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                          18),

                  boxShadow: const [

                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),

                child: ExpansionTile(

                  tilePadding:
                      const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),

                  collapsedIconColor:
                      Colors.green,

                  iconColor: Colors.green,

                  title: Text(

                    tip["title"] ?? "",

                    style: const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  children: [

                    // 💬 COMMENTS
                    StreamBuilder<QuerySnapshot>(

                      stream: FirebaseFirestore
                          .instance
                          .collection("tips")
                          .doc(tip.id)
                          .collection("comments")
                          .orderBy(
                            "time",
                            descending: true,
                          )
                          .snapshots(),

                      builder: (context, snap) {

                        if (!snap.hasData) {

                          return const Padding(
                            padding:
                                EdgeInsets.all(20),
                            child:
                                CircularProgressIndicator(),
                          );
                        }

                        final comments =
                            snap.data!.docs;

                        if (comments.isEmpty) {

                          return const Padding(
                            padding:
                                EdgeInsets.all(15),
                            child: Text(
                              "No comments yet 💬",
                            ),
                          );
                        }

                        return Column(

                          children:
                              comments.map((c) {

                            final data =
                                c.data()
                                    as Map<String,
                                        dynamic>;

                            return Container(

                              margin:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),

                              padding:
                                  const EdgeInsets
                                      .all(12),

                              decoration:
                                  BoxDecoration(

                                color:
                                    const Color(
                                        0xFFF8FFF9),

                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),
                              ),

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  // 💬 USER COMMENT
                                  Text(

                                    data["comment"] ??
                                        "",

                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight
                                              .w600,

                                      fontSize: 14,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 5),

                                  // 📧 EMAIL
                                  Text(

                                    data["email"] ??
                                        "No email",

                                    style:
                                        const TextStyle(
                                      color:
                                          Colors.grey,

                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 10),

                                  // 🛠 ADMIN REPLIES
                                  StreamBuilder<
                                      QuerySnapshot>(

                                    stream:
                                        FirebaseFirestore
                                            .instance
                                            .collection(
                                                "tips")
                                            .doc(
                                                tip.id)
                                            .collection(
                                                "comments")
                                            .doc(c.id)
                                            .collection(
                                                "replies")
                                            .orderBy(
                                                "time")
                                            .snapshots(),

                                    builder: (context,
                                        replySnap) {

                                      if (!replySnap
                                          .hasData) {

                                        return const SizedBox();
                                      }

                                      final replies =
                                          replySnap
                                              .data!
                                              .docs;

                                      if (replies
                                          .isEmpty) {

                                        return const SizedBox();
                                      }

                                      return Column(

                                        children:
                                            replies
                                                .map(
                                                    (r) {

                                          final reply =
                                              r.data()
                                                  as Map<
                                                      String,
                                                      dynamic>;

                                          return Container(

                                            margin:
                                                const EdgeInsets
                                                    .only(
                                              top: 8,
                                            ),

                                            padding:
                                                const EdgeInsets
                                                    .all(
                                                        10),

                                            decoration:
                                                BoxDecoration(

                                              color: Colors
                                                  .green
                                                  .withOpacity(
                                                      0.1),

                                              borderRadius:
                                                  BorderRadius.circular(
                                                      12),
                                            ),

                                            child: Row(

                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,

                                              children: [

                                                const Icon(
                                                  Icons
                                                      .admin_panel_settings,
                                                  color:
                                                      Colors.green,
                                                  size:
                                                      18,
                                                ),

                                                const SizedBox(
                                                    width:
                                                        8),

                                                Expanded(

                                                  child:
                                                      Column(

                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,

                                                    children: [

                                                      const Text(

                                                        "Admin Reply",

                                                        style:
                                                            TextStyle(
                                                          color:
                                                              Colors.green,

                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),

                                                      const SizedBox(
                                                          height:
                                                              4),

                                                      Text(
                                                        reply["text"] ??
                                                            "",
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    },
                                  ),

                                  const SizedBox(
                                      height: 10),

                                  // 💬 REPLY BUTTON
                                  Align(

                                    alignment:
                                        Alignment
                                            .centerRight,

                                    child:
                                        ElevatedButton
                                            .icon(

                                      style:
                                          ElevatedButton
                                              .styleFrom(

                                        backgroundColor:
                                            Colors
                                                .green,

                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius
                                                  .circular(
                                                      10),
                                        ),
                                      ),

                                      onPressed: () {

                                        TextEditingController
                                            controller =
                                            TextEditingController();

                                        showDialog(

                                          context:
                                              context,

                                          builder:
                                              (_) =>
                                                  AlertDialog(

                                            title:
                                                const Text(
                                              "Reply as Admin 💬",
                                            ),

                                            content:
                                                TextField(

                                              controller:
                                                  controller,

                                              decoration:
                                                  const InputDecoration(
                                                hintText:
                                                    "Write reply...",
                                              ),
                                            ),

                                            actions: [

                                              TextButton(

                                                onPressed:
                                                    () {
                                                  Navigator.pop(
                                                      context);
                                                },

                                                child:
                                                    const Text(
                                                  "Cancel",
                                                ),
                                              ),

                                              ElevatedButton(

                                                style:
                                                    ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.green,
                                                ),

                                                onPressed:
                                                    () async {

                                                  await replyToComment(
                                                    tip.id,
                                                    c.id,
                                                    controller.text,
                                                  );

                                                  Navigator.pop(
                                                      context);
                                                },

                                                child:
                                                    const Text(
                                                  "Send",
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },

                                      icon: const Icon(
                                        Icons.reply,
                                        size: 18,
                                      ),

                                      label:
                                          const Text(
                                        "Reply",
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
    );
  }
}