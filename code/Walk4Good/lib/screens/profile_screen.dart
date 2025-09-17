import 'package:Walk4Good/style/others.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:Walk4Good/screens/welcome_screen.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';

import '../style/colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _stepGoalController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF25E6DC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: kVerticalPaddingL, horizontal: kHorizontalPaddingS),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Center(child: Text("Screen Profile", style: kTextBlack)),
              const SizedBox(height: kSpacing),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _stepGoalController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Nouvel objectif de pas',
                            icon: Icon(Icons.directions_walk), // Icône ajoutée ici
                          ),
                        ),
                      ),
                      const SizedBox(width: kSpacingS),
                      ElevatedButton(
                        onPressed: () {
                          int stepGoal =
                              int.tryParse(_stepGoalController.text) ?? 0;
                          updateStepGoal(stepGoal).then(
                                (value) {
                                  showSuccessSnackBar(context, "Mis à jour avec succès !");
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kButtonColor,
                        ),
                        child: const Text("Confirmer"),
                      ),
                    ],
                  ),
                  const SizedBox(height: kSpacing),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Nouveau nom d\'utilisateur',
                            icon: Icon(Icons.person), // Icône ajoutée ici
                          ),
                        ),
                      ),
                      const SizedBox(width: kSpacingS),
                      ElevatedButton(
                        onPressed: () {
                          String username = _usernameController.text.trim();
                          updateUsername(username).then(
                                (value) {
                              showSuccessSnackBar(context, "Mis à jour avec succès !");
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kButtonColor,
                        ),
                        child: const Text("Confirmer"),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: kSpacing),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () {
                    FirebaseAuth.instance.signOut();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomeScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kButtonColor,
                  ),
                  child: const Text(
                    "Déconnexion",
                    style: kTextBlackS,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> updateStepGoal(int stepsGoal) async {
    try {
      // Référence à la collection "users"
      CollectionReference users =
      FirebaseFirestore.instance.collection('users');

      // Ajoutez un document avec l'e-mail comme identifiant
      await users.doc(FirebaseAuth.instance.currentUser?.email).update(
        {'stepsGoal': stepsGoal},
      );

    } catch (e) {
      if (kDebugMode) {
        print("Erreur lors de la mise à jour de l'objectif de pas: $e");
      }
    }
  }

  Future<void> updateUsername(String username) async {
    try {
      // Référence à la collection "users"
      CollectionReference users =
      FirebaseFirestore.instance.collection('users');

      // Ajoutez un document avec l'e-mail comme identifiant
      await users.doc(FirebaseAuth.instance.currentUser?.email).update(
        {'username': username},
      );
    } catch (e) {
      if (kDebugMode) {
        print("Erreur lors de la mise à jour du Username: $e");
      }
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
