import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:sustainable_living_guide/screens/auth/login_screen.dart';

import 'package:sustainable_living_guide/screens/user/home_screen.dart';
import 'package:sustainable_living_guide/screens/user/tips_screen.dart';
import 'package:sustainable_living_guide/screens/user/rank_screen.dart';
import 'package:sustainable_living_guide/screens/user/reward_screen.dart';
import 'package:sustainable_living_guide/screens/user/profile_screen.dart';
import 'package:sustainable_living_guide/screens/user/cal_screen.dart';
import 'package:sustainable_living_guide/screens/user/challenge_screen.dart';

import 'package:sustainable_living_guide/utils/utils.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() =>
      _MainScreenState();
}

// 🚪 LOGOUT FUNCTION
Future logout(context) async {

  try {

    await FirebaseAuth.instance.signOut();

    Navigator.pushReplacement(
      context,

      MaterialPageRoute(
        builder: (context) =>
            const LoginScreen(),
      ),
    );

  } catch (e) {

    Utils.showMessage(
      context,
      e.toString(),
    );
  }
}

class _MainScreenState
    extends State<MainScreen> {

  int currentIndex = 0;

  // 📱 ALL PAGES
  final List<Widget> pages = [

    const HomeScreen(),

    // 🌿 TIPS SCREEN
    const TipsScreen(),

    const RankScreen(),
    const RewardScreen(),
    const ProfileScreen(),
    const CalScreen(),
    const ChallengeScreen(),
  ];

  // 🌟 TITLES
  final List<String> titles = [

    "Home 🌿",
    "Tips 🌱",
    "Leaderboard 🏆",
    "Rewards 🎁",
    "Profile 👤",
    "Calculator 🧮",
    "Challenges 🌱",
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF4FFF7),

      // 🌟 APPBAR
      appBar: AppBar(

        elevation: 0,

        flexibleSpace: Container(

          decoration: const BoxDecoration(

            gradient: LinearGradient(
              colors: [

                Color(0xFF00C853),
                Color(0xFF1DE9B6),
              ],
            ),
          ),
        ),

        title: Text(
          titles[currentIndex],

          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),

        centerTitle: true,

        actions: [

          // 🚪 LOGOUT
          IconButton(

            onPressed: () {
              logout(context);
            },

            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),

      // 📱 BODY
      body: AnimatedSwitcher(

        duration:
            const Duration(milliseconds: 400),

        child: pages[currentIndex],
      ),

      // 🌿 BOTTOM NAVIGATION
      bottomNavigationBar: Container(

        margin: const EdgeInsets.all(12),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(25),

          boxShadow: const [

            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
            ),
          ],
        ),

        child: ClipRRect(

          borderRadius:
              BorderRadius.circular(25),

          child: BottomNavigationBar(

            type:
                BottomNavigationBarType.fixed,

            currentIndex: currentIndex,

            backgroundColor: Colors.white,

            elevation: 0,

            selectedItemColor: Colors.green,

            unselectedItemColor:
                Colors.grey,

            selectedLabelStyle:
                const TextStyle(
              fontWeight: FontWeight.bold,
            ),

            onTap: (index) {

              setState(() {
                currentIndex = index;
              });
            },

            items: const [

              BottomNavigationBarItem(
                icon:
                    Icon(Icons.home_rounded),
                label: "Home",
              ),

              BottomNavigationBarItem(
                icon:
                    Icon(Icons.eco_rounded),
                label: "Tips",
              ),

              BottomNavigationBarItem(
                icon: Icon(
                    Icons.emoji_events_rounded),
                label: "Rank",
              ),

              BottomNavigationBarItem(
                icon: Icon(
                    Icons.card_giftcard_rounded),
                label: "Reward",
              ),

              BottomNavigationBarItem(
                icon:
                    Icon(Icons.person_rounded),
                label: "Profile",
              ),

              BottomNavigationBarItem(
                icon:
                    Icon(Icons.calculate_rounded),
                label: "Cal",
              ),

              BottomNavigationBarItem(
                icon:
                    Icon(Icons.flag_rounded),
                label: "Challenge",
              ),
            ],
          ),
        ),
      ),
    );
  }
}