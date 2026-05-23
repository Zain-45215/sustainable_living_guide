import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageTipsScreen extends StatelessWidget {
  const ManageTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF7),

      appBar: AppBar(
        title: const Text("Manage Tips 🌿"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("tips")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tips = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: tips.length,

            itemBuilder: (context, index) {

              final doc = tips[index];
              final data = doc.data() as Map<String, dynamic>;

              final id = doc.id; // 🔥 IMPORTANT FIX

              String title = data["title"] ?? "";
              String description = data["description"] ?? "";

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    )
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(description),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [

                        // ✏️ EDIT
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),

                          onPressed: () {
                            _editTip(context, id, title, description);
                          },
                        ),

                        // 🗑 DELETE
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),

                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection("tips")
                                .doc(id)
                                .delete();
                          },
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

  void _editTip(
    BuildContext context,
    String id,
    String oldTitle,
    String oldDesc,
  ) {

    final titleController = TextEditingController(text: oldTitle);
    final descController = TextEditingController(text: oldDesc);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Tip ✏️"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),

              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),

              onPressed: () async {

                await FirebaseFirestore.instance
                    .collection("tips")
                    .doc(id)
                    .update({
                  "title": titleController.text,
                  "description": descController.text,
                });

                Navigator.pop(context);
              },

              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }
}