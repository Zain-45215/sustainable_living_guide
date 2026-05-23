import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() =>
      _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // 🗑 DELETE USER
  Future<void> deleteUser(String uid) async {
    await firestore.collection("users").doc(uid).delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text("User Deleted 🗑"),
      ),
    );
  }

  // ⭐ REAL-TIME + / - POINT SYSTEM (UPDATED LOGIC)
  Future<void> updatePoints(String uid, int currentPoints) async {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Add / Subtract Points ⭐"),

          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: "Example: 10 or -5",
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                int change = int.tryParse(controller.text) ?? 0;

                int newPoints = currentPoints + change;

                String status = newPoints < 0 ? "blocked" : "active";

                await firestore.collection("users").doc(uid).update({
                  "points": newPoints,
                  "status": status,
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.green,
                    content: Text("Points Updated Successfully ⭐"),
                  ),
                );
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  // 🚫🟢 BLOCK / UNBLOCK
  Future<void> toggleBlockUser(String uid, String status) async {
    String newStatus = status == "blocked" ? "active" : "blocked";

    await firestore.collection("users").doc(uid).update({
      "status": newStatus,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            newStatus == "blocked" ? Colors.red : Colors.green,
        content: Text(
          newStatus == "blocked"
              ? "User Blocked 🚫"
              : "User Unblocked 🟢",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Manage Users 👥"),
        backgroundColor: Colors.green,
        elevation: 0,
      ),

      body: Column(
        children: [

          // 🌟 HEADER (UNCHANGED)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.teal],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),

            child: const Text(
              "All Registered Users 👥",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 📊 USERS LIST (REAL TIME)
          Expanded(
            child: StreamBuilder(
              stream: firestore.collection("users").snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs;

                if (users.isEmpty) {
                  return const Center(child: Text("No Users Found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: users.length,

                  itemBuilder: (context, index) {
                    final user = users[index];
                    final data = user.data();

                    String status = data["status"] ?? "active";
                    int points = data["points"] ?? 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),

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

                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),

                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            (data["name"] ?? "U")[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),

                        title: Text(
                          data["name"] ?? "No Name",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text(data["email"] ?? ""),
                            Text("Points: $points"),

                            const SizedBox(height: 5),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),

                              decoration: BoxDecoration(
                                color: status == "blocked"
                                    ? Colors.red.shade100
                                    : Colors.green.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),

                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  color: status == "blocked"
                                      ? Colors.red
                                      : Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            // ⭐ POINTS UPDATE (NEW LOGIC)
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue),
                              onPressed: () {
                                updatePoints(user.id, points);
                              },
                            ),

                            // 🚫 BLOCK / UNBLOCK
                            IconButton(
                              icon: Icon(
                                status == "blocked"
                                    ? Icons.lock_open
                                    : Icons.lock,
                                color: status == "blocked"
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              onPressed: () {
                                toggleBlockUser(user.id, status);
                              },
                            ),

                            // 🗑 DELETE
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () {
                                deleteUser(user.id);
                              },
                            ),
                          ],
                        ),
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