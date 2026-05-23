// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   State<RegisterScreen> createState() =>
//       _RegisterScreenState();
// }

// class _RegisterScreenState
//     extends State<RegisterScreen> {

//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();

//   String? nameError;
//   String? emailError;
//   String? passwordError;

//   bool loading = false;
//   bool hidePassword = true;

//   // 🚀 REGISTER FUNCTION (UPDATED)
//   Future<void> register() async {

//     FocusScope.of(context).unfocus();

//     setState(() {
//       nameError = null;
//       emailError = null;
//       passwordError = null;
//     });

//     if (nameController.text.trim().isEmpty) {
//       setState(() => nameError = "Enter your name");
//       return;
//     }

//     if (emailController.text.trim().isEmpty) {
//       setState(() => emailError = "Enter your email");
//       return;
//     }

//     if (passwordController.text.trim().length < 6) {
//       setState(() => passwordError = "Min 6 characters required");
//       return;
//     }

//     try {

//       setState(() => loading = true);

//       // 🔥 CREATE USER
//       UserCredential userCredential =
//           await FirebaseAuth.instance
//               .createUserWithEmailAndPassword(
//         email: emailController.text.trim(),
//         password: passwordController.text.trim(),
//       );

//       String uid = userCredential.user!.uid;

//       // 🔥 SAVE USER DATA (ROLE + POINTS ADDED)
//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(uid)
//           .set({

//         "uid": uid,
//         "name": nameController.text.trim(),
//         "email": emailController.text.trim(),

//         // 👇 ROLE SYSTEM
//         "role": "user",

//         // 🏆 POINT SYSTEM START
//         "points": 0,

//         "createdAt": FieldValue.serverTimestamp(),
//       });

//       setState(() => loading = false);

//       // ✅ SUCCESS
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           backgroundColor: Colors.green,
//           content: Text("Account Created 🌱"),
//         ),
//       );

//       Navigator.pop(context);

//     } on FirebaseAuthException catch (e) {

//       setState(() => loading = false);

//       if (e.code == "email-already-in-use") {
//         setState(() => emailError = "Email already exists");
//       } else if (e.code == "invalid-email") {
//         setState(() => emailError = "Invalid email");
//       } else if (e.code == "weak-password") {
//         setState(() => passwordError = "Weak password");
//       } else {
//         showMessage(e.message ?? "Registration failed");
//       }

//     } catch (e) {

//       setState(() => loading = false);
//       showMessage(e.toString());
//     }
//   }

//   void showMessage(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         backgroundColor: Colors.red,
//         content: Text(msg),
//       ),
//     );
//   }

//   InputDecoration fieldStyle({
//     required String label,
//     required IconData icon,
//     String? error,
//     Widget? suffix,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       errorText: error,
//       prefixIcon: Icon(icon, color: Colors.green),
//       suffixIcon: suffix,
//       filled: true,
//       fillColor: Colors.grey.shade100,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(15),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(

//       body: Container(

//         width: double.infinity,

//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color(0xFF00C853),
//               Color(0xFF1DE9B6),
//               Color(0xFF69F0AE),
//             ],
//           ),
//         ),

//         child: Center(

//           child: SingleChildScrollView(

//             padding: const EdgeInsets.all(20),

//             child: Container(

//               padding: const EdgeInsets.all(25),

//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(30),
//               ),

//               child: Column(

//                 mainAxisSize: MainAxisSize.min,

//                 children: [

//                   const Icon(
//                     Icons.person_add,
//                     size: 70,
//                     color: Colors.green,
//                   ),

//                   const SizedBox(height: 20),

//                   const Text(
//                     "Create Account 🌱",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 25),

//                   // NAME
//                   TextField(
//                     controller: nameController,
//                     decoration: fieldStyle(
//                       label: "Full Name",
//                       icon: Icons.person,
//                       error: nameError,
//                     ),
//                   ),

//                   const SizedBox(height: 15),

//                   // EMAIL
//                   TextField(
//                     controller: emailController,
//                     decoration: fieldStyle(
//                       label: "Email",
//                       icon: Icons.email,
//                       error: emailError,
//                     ),
//                   ),

//                   const SizedBox(height: 15),

//                   // PASSWORD
//                   TextField(
//                     controller: passwordController,
//                     obscureText: hidePassword,
//                     decoration: fieldStyle(
//                       label: "Password",
//                       icon: Icons.lock,
//                       error: passwordError,
//                       suffix: IconButton(
//                         icon: Icon(
//                           hidePassword
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                         ),
//                         onPressed: () {
//                           setState(() {
//                             hidePassword = !hidePassword;
//                           });
//                         },
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 25),

//                   SizedBox(
//                     width: double.infinity,
//                     height: 50,

//                     child: ElevatedButton(
//                       onPressed: loading ? null : register,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                       ),

//                       child: loading
//                           ? const CircularProgressIndicator(
//                               color: Colors.white,
//                             )
//                           : const Text("REGISTER"),
//                     ),
//                   ),

//                   const SizedBox(height: 10),

//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text("Already have account? Login"),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool hidePassword = true;
  bool autoValidate = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> register() async {

    FocusScope.of(context).unfocus();

    setState(() {
      autoValidate = true;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {

      setState(() {
        loading = true;
      });

      UserCredential userCredential =
          await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({

        "uid": uid,
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "role": "user",
        "points": 0,
        "createdAt": FieldValue.serverTimestamp(),
      });

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Account Created 🌱"),
        ),
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      setState(() {
        loading = false;
      });

      String message = "Registration failed";

      if (e.code == "email-already-in-use") {
        message = "Email already exists";
      } else if (e.code == "invalid-email") {
        message = "Invalid email";
      } else if (e.code == "weak-password") {
        message = "Password is too weak";
      }

      showMessage(message);

    } catch (e) {

      setState(() {
        loading = false;
      });

      showMessage(e.toString());
    }
  }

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
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.green),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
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

              child: Form(

                key: _formKey,

                autovalidateMode:
                    autoValidate
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,

                child: Column(

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    const Icon(
                      Icons.person_add,
                      size: 70,
                      color: Colors.green,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Create Account 🌱",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    TextFormField(
                      controller: nameController,
                      decoration: fieldStyle(
                        label: "Full Name",
                        icon: Icons.person,
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Enter your name";
                        }

                        if (value.trim().length < 3) {
                          return "Minimum 3 characters";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: emailController,
                      keyboardType:
                          TextInputType.emailAddress,
                      decoration: fieldStyle(
                        label: "Email",
                        icon: Icons.email,
                      ),
                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Enter email";
                        }

                        final emailRegex =
                            RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );

                        if (!emailRegex.hasMatch(
                            value.trim())) {
                          return "Enter valid email";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: fieldStyle(
                        label: "Password",
                        icon: Icons.lock,
                        suffix: IconButton(
                          onPressed: () {
                            setState(() {
                              hidePassword =
                                  !hidePassword;
                            });
                          },
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      validator: (value) {

                        if (value == null ||
                            value.isEmpty) {
                          return "Enter password";
                        }

                        if (value.length < 6) {
                          return "Minimum 6 characters";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(

                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton(

                        onPressed:
                            loading
                                ? null
                                : register,

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.green,
                        ),

                        child:
                            loading
                                ? const CircularProgressIndicator(
                                    color:
                                        Colors.white,
                                  )
                                : const Text(
                                    "REGISTER",
                                  ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Already have account? Login",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}