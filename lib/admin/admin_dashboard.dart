import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'add_challenge_screen.dart';
import 'add_reward_screen.dart';
import 'add_tip_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_comments_screen.dart';
import 'admin_likes_screen.dart'; // ❤️ NEW ADD

import 'package:sustainable_living_guide/screens/auth/login_screen.dart';
import 'package:sustainable_living_guide/screens/user/rank_screen.dart';
import 'package:sustainable_living_guide/screens/user/manage_users_screen.dart';
import 'package:sustainable_living_guide/utils/utils.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      Utils.showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2FFF5),

      appBar: AppBar(
        title: const Text("Admin Dashboard 👑"),
        backgroundColor: Colors.green,
        elevation: 0,

        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // 🌟 HEADER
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
                    "Welcome Admin 👑",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Manage your Eco App",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🧩 GRID MENU
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,

                children: [

                  adminCard(
                    "Challenges",
                    Icons.flag,
                    Colors.green,
                    const AddChallengeScreen(),
                  ),

                  adminCard(
                    "Rewards",
                    Icons.card_giftcard,
                    Colors.orange,
                    const AddRewardScreen(),
                  ),

                  adminCard(
                    "Tips",
                    Icons.eco,
                    Colors.teal,
                    const AddTipScreen(),
                  ),

                  adminCard(
                    "Leaderboard",
                    Icons.emoji_events,
                    Colors.amber,
                    const RankScreen(),
                  ),

                  adminCard(
                    "Users",
                    Icons.people,
                    Colors.blue,
                    const ManageUsersScreen(),
                  ),

                  // 💬 COMMENTS
                  adminCard(
                    "Comments 💬",
                    Icons.comment,
                    Colors.pink,
                    const AdminCommentsScreen(),
                  ),

                  // ❤️ LIKES (NEW)
                  adminCard(
                    "Likes ❤️",
                    Icons.favorite,
                    Colors.red,
                    const AdminLikesScreen(),
                  ),

                  adminCard(
                    "Profile",
                    Icons.person,
                    Colors.purple,
                    const AdminProfileScreen(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget adminCard(
    String title,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),

          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.9),
              color.withOpacity(0.6),
            ],
          ),

          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(icon, size: 40, color: Colors.white),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}