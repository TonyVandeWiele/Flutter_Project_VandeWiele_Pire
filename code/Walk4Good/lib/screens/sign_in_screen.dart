import 'package:Walk4Good/style/colors.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:Walk4Good/screens/screen_controller.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';

import '../style/others.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kMainColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: kVerticalPaddingL, horizontal: kHorizontalPaddingS),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  kPathLogo,
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Adresse Email',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre nom d\'utilisateur';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: kSpacing),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mot de passe',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre mot de passe';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: kSpacingXL),
                    ElevatedButton(
                      onPressed: () => onPressedLogIn(),
                      child: _loading
                          ? const CircularProgressIndicator()
                          : const Text(
                              'Connectez-vous',
                              style: kTextBlackXS,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void onPressedLogIn() {

    if (_formKey.currentState?.validate() ?? false) {

      setState(() {
        _loading = true;
      });

      FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
      ).then((value) async {

        updateLastConnectionDate();

        setState(() {
          _loading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ScreenContoller(),
          ),
        );
      }).onError((error, stackTrace) {
        setState(() {
          _loading = false;
        });

        showSuccessSnackBar(context, error.toString());
      });
    }
  }

  void updateLastConnectionDate() async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final User? user = auth.currentUser;

    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.email)
          .update({'lastConnectionDate': Timestamp.now()});
    }
  }
  void showSuccessSnackBar(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: kSnackBarDuration),
      ),
    );
  }
}
