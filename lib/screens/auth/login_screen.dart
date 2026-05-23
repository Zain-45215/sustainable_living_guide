import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:sustainable_living_guide/admin/admin_dashboard.dart';
import 'package:sustainable_living_guide/screens/main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? passwordError;

  bool loading = false;
  bool hidePassword = true;

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(msg),
      ),
    );
  }

  InputDecoration fieldStyle({
    required String label,
    required IconData icon,
    String? error,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      errorText: error,
      prefixIcon: Icon(icon, color: Colors.green),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  // 🔐 SAFE LOGIN FUNCTION
  Future<void> login() async {

    FocusScope.of(context).unfocus();

    setState(() {
      emailError = null;
      passwordError = null;
      loading = true;
    });

    if (emailController.text.trim().isEmpty) {
      setState(() {
        loading = false;
        emailError = "Enter email";
      });
      return;
    }
    if (!emailController.text.toString().contains('@')) {
      setState(() {
        loading = false;
        emailError = "Enter proper email @";
      });
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      setState(() {
        loading = false;
        passwordError = "Enter password";
      });
      return;
    }

    try {

      // 🔥 FIREBASE LOGIN
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // 🔥 GET USER DATA (SAFE)
      DocumentSnapshot userDoc =
          await FirebaseFirestore.instance
              .collection("users")
              .doc(uid)
              .get();

      if (!userDoc.exists || userDoc.data() == null) {
        setState(() => loading = false);
        showMessage("User data not found");
        return;
      }

      Map<String, dynamic> data =
          userDoc.data() as Map<String, dynamic>;

      String role = data["role"] ?? "user";
      String status = data["status"] ?? "active";

      // 🚫 BLOCK CHECK
      if (status == "blocked") {
        await FirebaseAuth.instance.signOut();

        setState(() => loading = false);

        showMessage("You are blocked by admin 🚫");
        return;
      }

      setState(() => loading = false);

      // 🚀 NAVIGATION
      if (role == "admin") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminDashboard(),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const MainScreen(),
          ),
        );
      }

    } catch (e) {

      setState(() => loading = false);
      showMessage(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF00C853),
              Color(0xFF1DE9B6),
              Color(0xFF69F0AE),
            ],
          ),
        ),

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Container(
              padding: const EdgeInsets.all(25),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [

                  const Icon(
                    Icons.eco,
                    size: 80,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Eco Login 🌱",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // EMAIL
                  TextField(
                    controller: emailController,
                    decoration: fieldStyle(
                      label: "Email",
                      icon: Icons.email,
                      error: emailError,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // PASSWORD
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: fieldStyle(
                      label: "Password",
                      icon: Icons.lock,
                      error: passwordError,
                      suffix: IconButton(
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),

                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text("LOGIN"),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text("Create Account"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}