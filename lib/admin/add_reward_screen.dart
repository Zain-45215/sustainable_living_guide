import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';

class AddRewardScreen extends StatefulWidget {
  const AddRewardScreen({super.key});

  @override
  State<AddRewardScreen> createState() =>
      _AddRewardScreenState();
}

class _AddRewardScreenState extends State<AddRewardScreen> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final pointsController = TextEditingController();

  final FirestoreService service = FirestoreService();

  bool loading = false;

  Future<void> saveReward() async {

    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        pointsController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields 🎁"),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {

      await service.addReward(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        points: int.parse(pointsController.text.trim()),
      );

      titleController.clear();
      descriptionController.clear();
      pointsController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Reward Added Successfully 🎉"),
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Error: $e"),
        ),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFF6),

      appBar: AppBar(
        title: const Text("Add Reward 🎁"),
        backgroundColor: Colors.green,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // 🌟 HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.green, Colors.teal],
                ),
                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Create Reward 🎁",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Add eco rewards for users",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🧩 INPUT FIELDS
            _input(titleController, "Reward Title", Icons.card_giftcard),
            const SizedBox(height: 12),

            _input(descriptionController, "Description",
                Icons.description,
                maxLines: 4),
            const SizedBox(height: 12),

            _input(pointsController, "Points Required", Icons.star,
                isNumber: true),

            const SizedBox(height: 25),

            // 🚀 BUTTON
            GestureDetector(
              onTap: loading ? null : saveReward,

              child: Container(
                width: double.infinity,
                height: 55,

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.green, Colors.teal],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),

                child: Center(
                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          "Add Reward 🎁",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🎨 INPUT WIDGET
  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Container(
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
        controller: controller,
        keyboardType:
            isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,

        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.green),

          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(15),
        ),
      ),
    );
  }
}