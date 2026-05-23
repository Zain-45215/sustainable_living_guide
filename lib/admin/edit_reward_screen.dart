import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditRewardScreen extends StatefulWidget {
  final String rewardId;
  final String title;
  final String description;
  final int points;

  const EditRewardScreen({
    super.key,
    required this.rewardId,
    required this.title,
    required this.description,
    required this.points,
  });

  @override
  State<EditRewardScreen> createState() => _EditRewardScreenState();
}

class _EditRewardScreenState extends State<EditRewardScreen> {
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

  Future<void> updateReward() async {
    try {
      await FirebaseFirestore.instance
          .collection("rewards")
          .doc(widget.rewardId)
          .update({
        "title": titleController.text.trim(),
        "description": descController.text.trim(),
        "points": int.tryParse(pointsController.text.trim()) ?? 0,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Reward Updated Successfully ✅"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );
    }
  }

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Edit Reward ✏️"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration: inputStyle("Reward Title"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descController,
              maxLines: 3,
              decoration: inputStyle("Description"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: inputStyle("Points"),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                onPressed: updateReward,

                child: const Text(
                  "UPDATE REWARD ✅",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
