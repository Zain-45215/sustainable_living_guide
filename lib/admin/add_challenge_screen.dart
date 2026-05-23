import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddChallengeScreen extends StatefulWidget {
  const AddChallengeScreen({super.key});

  @override
  State<AddChallengeScreen> createState() => _AddChallengeScreenState();
}

class _AddChallengeScreenState extends State<AddChallengeScreen> {
  final title = TextEditingController();
  final desc = TextEditingController();
  final points = TextEditingController();

  Future<void> addChallenge() async {
    await FirebaseFirestore.instance.collection("challenges").add({
      "title": title.text,
      "description": desc.text,
      "points": int.tryParse(points.text) ?? 0,
      "createdAt": Timestamp.now(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Challenge"),
        backgroundColor: Colors.green,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: "Description"),
            ),

            TextField(
              controller: points,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Points"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),

              onPressed: addChallenge,

              child: const Text("ADD CHALLENGE"),
            )
          ],
        ),
      ),
    );
  }
}