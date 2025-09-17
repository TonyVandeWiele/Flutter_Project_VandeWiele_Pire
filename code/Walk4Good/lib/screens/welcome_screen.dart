import 'package:Walk4Good/style/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dto/user.dart' as dto_user;
import 'package:dto/historique_pas.dart' as dto_histo;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:Walk4Good/screens/sign_in_screen.dart';
import 'package:Walk4Good/screens/screen_controller.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';

import '../style/others.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController = TextEditingController();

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
          padding: const EdgeInsets.symmetric(vertical: kSpacingXS, horizontal: kSpacingXS),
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
                    const SizedBox(height: kSpacingXS),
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
                    const SizedBox(height: kSpacing),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirmez le mot de passe',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez confirmer votre mot de passe';
                        }
                        if (value != _passwordController.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: kSpacingXL),
                    ElevatedButton(
                      onPressed: () => onPressedRegister(),
                      child: _loading ? const CircularProgressIndicator() :
                      const Text(
                        'Créez un compte',
                        style: kTextBlackXS,
                      ),
                    ),
                    const SizedBox(height: kSpacingS),
                    GestureDetector(
                      onTap: onPressedGoToSignIn,
                      child: const Text(
                        "Déjà un compte ? Connectez-vous",
                        style: kSignInLink,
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

  void onPressedRegister() {

    if (_formKey.currentState?.validate() ?? false) {

      setState(() {
        _loading = true;
      });

      FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
      ).then((authResult) {

        // Enregistrez des informations supplémentaires dans Cloud Firestore
        String username = FirebaseAuth.instance.currentUser?.email
            ?.split('@')
            .first ?? "Anonymous";

        ajouterUtilisateur(authResult.user!.email ?? "Anonymous@gmail.com", dto_user.User(uid: authResult.user!.uid, username: username, profilePicture: "default_img.png", stepsUnclaimed: 0 ,stepsCount: 0, stepsGoal: 6000, money: 0.0 ,registrationDate: Timestamp.now(), lastConnectionDate: Timestamp.now()))
            .then((value) => print("Utilisateur ajouté"))
            .onError((error, stackTrace) => print("Erreur lors de l'ajout de l'utilisateur : $error"));

        setState(() {
          _loading = false;
        });

        // Naviguez vers l'écran suivant
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ScreenContoller(),
          ),
        );
      }).onError(
        (error, stackTrace) {

          setState(() {
            _loading = false;
          });

          showSuccessSnackBar(context, error.toString());
        },
      );
    }
  }

  //Vers la page de connexion
  void onPressedGoToSignIn() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SignInScreen(),
      ),
    );
  }

  // Code pour ajouter des données à Firestore
  Future<void> ajouterUtilisateur(String email, dto_user.User user) async {
    /*try {
      // Référence à la collection "users"
      CollectionReference users = FirebaseFirestore.instance.collection('users');

      // Ajoutez un document avec l'e-mail comme identifiant
      await users.doc(email).set(
        user.toJson(),
      );

    } catch (e) {
      if (kDebugMode) {
        print("Erreur lors de lajout de lutilisateur: $e");
      }
    }*/

    try {
      dto_histo.HistoriquePas defaultHistorique = dto_histo.HistoriquePas(
        lu: 0,
        ma: 0,
        me: 0,
        je: 0,
        ve: 0,
        sa: 0,
        di: 0,
        date: premierjourtotimestamp(),
      );
      // Référence à la collection "users"
      CollectionReference<Map<String, dynamic>> users =
      FirebaseFirestore.instance.collection('users');

      // Ajoutez un document avec l'e-mail comme identifiant
      DocumentReference<Map<String, dynamic>> userDocRef = users.doc(email);
      await userDocRef.set(user.toJson());

      // Créez une référence à la sous-collection "Historique" dans le document de l'utilisateur
      CollectionReference<Map<String, dynamic>> historiquecollectionref =
      userDocRef.collection('Historique');

      // Maintenant, vous pouvez utiliser 'historiquecollectionref' pour ajouter des documents
      // à la sous-collection "Historique" si nécessaire.
      DocumentReference<Map<String, dynamic>> dateref = historiquecollectionref.doc(premierjourtostring());
      await dateref.set(defaultHistorique.toJson());
    } catch (e) {
      if (kDebugMode) {
        print("Erreur lors de l'ajout de l'utilisateur: $e");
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

  String premierjourtostring() {
    // Obtenir le jour de la semaine (1 pour lundi, 7 pour dimanche)
    int jourDeLaSemaine = DateTime.now().weekday;

    // Calculer la différence entre le jour actuel et le premier jour (lundi)
    int difference = jourDeLaSemaine - DateTime.monday;

    // Soustraire la différence pour obtenir la date du premier jour de la semaine
    DateTime premierJour = DateTime.now().subtract(Duration(days: difference));

    // Formater la date au format "jj_mm_yy"
    String formattedDate = '${premierJour.day}_${premierJour.month}_${premierJour.year % 100}';

    return formattedDate;
  }

  Timestamp premierjourtotimestamp(){
    // Obtenir le jour de la semaine (1 pour lundi, 7 pour dimanche)
    int jourDeLaSemaine = DateTime.now().weekday;

    // Calculer la différence entre le jour actuel et le premier jour (lundi)
    int difference = jourDeLaSemaine - DateTime.monday;

    // Soustraire la différence pour obtenir la date du premier jour de la semaine
    DateTime premierJour = DateTime.now().subtract(Duration(days: difference));

    // Remettre l'heure à 00:00:00 pour obtenir le début du jour
    DateTime debutDuJour = DateTime(premierJour.year, premierJour.month, premierJour.day);

    // Créer un Timestamp à partir de la date
    return Timestamp.fromDate(debutDuJour);
  }
}
