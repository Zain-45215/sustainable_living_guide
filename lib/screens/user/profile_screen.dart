import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  final user =
      FirebaseAuth.instance.currentUser;

  // 🚪 LOGOUT
  Future<void> logout() async {

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
//

      body: StreamBuilder<DocumentSnapshot>(

        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user!.uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final data =
              snapshot.data!.data()
                  as Map<String, dynamic>;

          String name =
              data["name"] ?? "No Name";

          String email =
              data["email"] ?? "No Email";

          int points =
              data["points"] ?? 0;

          return SingleChildScrollView(

            padding:
                const EdgeInsets.all(20),

            child: Column(

              children: [

                const SizedBox(height: 20),

                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green,

                  child: Text(
                    name.isNotEmpty
                        ? name[0]
                            .toUpperCase()
                        : "U",

                    style: const TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  name,

                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(email),

                const SizedBox(height: 30),

                // 🌱 POINTS CARD
                Container(
                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.green.shade50,

                    borderRadius:
                        BorderRadius.circular(
                            15),
                  ),

                  child: Column(
                    children: [

                      const Text(
                        "Eco Points 🌱",

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "$points",

                        style: const TextStyle(
                          fontSize: 30,
                          color: Colors.green,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // 🎁 REDEEMED REWARDS
                const Align(
                  alignment:
                      Alignment.centerLeft,

                  child: Text(
                    "Redeemed Rewards 🎁",

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                StreamBuilder<QuerySnapshot>(

                  stream:
                      FirebaseFirestore.instance
                          .collection("users")
                          .doc(user!.uid)
                          .collection(
                              "redeemedRewards")
                          .snapshots(),

                  builder:
                      (context, rewardSnapshot) {

                    if (!rewardSnapshot
                        .hasData) {

                      return const CircularProgressIndicator();
                    }

                    final rewards =
                        rewardSnapshot
                            .data!.docs;

                    if (rewards.isEmpty) {

                      return const Padding(
                        padding:
                            EdgeInsets.only(
                                top: 10),

                        child: Text(
                          "No Rewards Redeemed",
                        ),
                      );
                    }

                    return ListView.builder(

                      shrinkWrap: true,

                      physics:
                          const NeverScrollableScrollPhysics(),

                      itemCount:
                          rewards.length,

                      itemBuilder:
                          (context, index) {

                        final reward =
                            rewards[index]
                                    .data()
                                as Map<String,
                                    dynamic>;

                        return Card(

                          margin:
                              const EdgeInsets.only(
                                  bottom: 10),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        15),
                          ),

                          child: ListTile(

                            leading:
                                const Icon(
                              Icons
                                  .card_giftcard,

                              color:
                                  Colors.green,
                            ),

                            title: Text(
                              reward["title"] ??
                                  "",
                            ),

                            subtitle: Text(
                              "${reward["points"]} Points",
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}