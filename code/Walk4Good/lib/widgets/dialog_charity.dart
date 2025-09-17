import 'package:Walk4Good/style/spacings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dto/user.dart' as dto_user;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DialogCharity extends StatefulWidget {
  final String name;
  final String url;
  final String description;

  const DialogCharity({
    super.key,
    required this.name,
    required this.url,
    required this.description,
  });

  @override
  _DialogCharity createState() => _DialogCharity();
}

class _DialogCharity extends State<DialogCharity> {
  final TextEditingController _amountController = TextEditingController();
  late ScaffoldMessengerState scaffoldMessenger;

  @override
  Widget build(BuildContext context) {
    scaffoldMessenger = ScaffoldMessenger.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingXL),
      child: AlertDialog(
        title: Text(widget.name),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Text(widget.description),
              ),
            ),
            const SizedBox(height: kSpacing),
            Text(
              'Site Web : ${widget.url}',
            ),
            const SizedBox(height: kSpacingS),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant :',
                prefixIcon: Icon(Icons.account_balance_wallet),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Ferme la boîte de dialogue
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              _donate(double.tryParse(_amountController.text) ?? 0, context);
              Navigator.of(context).pop(); // Ferme la boîte de dialogue
            },
            child: const Text('Donner'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _donate(double value, BuildContext context) async {
    User? user = FirebaseAuth.instance.currentUser;

    double currentMoney;
    double updatedMoney;

    //Récupération de montant du portefeuille du user
    if (FirebaseAuth.instance.currentUser != null)
    {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.email)
          .get();

      dto_user.User userData =
          dto_user.User.fromJson(userSnapshot.data() ?? {});

      //Mise à jour du portefeuille du user
      currentMoney = userData.money;
      updatedMoney = currentMoney - value;
      updatedMoney = double.parse(updatedMoney.toStringAsFixed(2)); //Permet de limiter le nbr de chiffre après la virgule
      if (updatedMoney < 0 || value <= 0) {
        // Afficher un snack bar pour informer l'utilisateur que le solde est insuffisant
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Fonds insuffisants pour effectuer la donation.'),
          ),
        );
        return;
      }


      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.email)
          .update({'money': updatedMoney});
    }
  }
}
