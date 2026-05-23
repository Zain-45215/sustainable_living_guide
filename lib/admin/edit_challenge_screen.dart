import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditChallengeScreen extends StatefulWidget {
  final String docId;
  final String title;
  final String description;
  final int points;

  const EditChallengeScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.description,
    required this.points,
  });

  @override
  State<EditChallengeScreen> createState() => _EditChallengeScreenState();
}

class _EditChallengeScreenState extends State<EditChallengeScreen> {
  late TextEditingController titleController;
  late TextEditingController descController;
  late TextEditingController pointsController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.title);
    descController = TextEditingController(text: widget.description);
    pointsController = TextEditingController(text: widget.points.toString());
  }

  Future<void> updateChallenge() async {
    await FirebaseFirestore.instance
        .collection("challenges")
        .doc(widget.docId)
        .update({
      "title": titleController.text,
      "description": descController.text,
      "points": int.tryParse(pointsController.text) ?? 0,
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.green,
        content: Text("Challenge Updated ✅"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Challenge ✏️"),
        backgroundColor: Colors.green,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Points"),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                onPressed: updateChallenge,
                child: const Text("UPDATE CHALLENGE"),
              ),
            )
          ],
        ),
      ),
    );
  }
}