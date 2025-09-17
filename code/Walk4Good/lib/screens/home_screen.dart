import 'dart:async';

import 'package:Walk4Good/style/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dto/historique_pas.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';
import 'package:Walk4Good/widgets/card_custom.dart';
import 'package:Walk4Good/widgets/gauge_step.dart';
import 'package:Walk4Good/widgets/profil_button.dart';
import 'package:sensors/sensors.dart';
import 'package:dto/user.dart' as dto_user;
import 'package:dto/historique_pas.dart' as dto_histo;

import '../style/others.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<double> _userAcceleration = [0, 0, 0];
  final double _stepThreshold = 6.0;

  bool _loading = true;

  late String username;
  late int _stepsCount; //Nombre de pas Total sur la journée
  late int
      _stepsUnclaimed; //Nombre de pas qui n'a pas encore été converti en argent
  late double _money;

  DateTime _lastStepTime = DateTime.now();

  late final User? user;
  late final Stream<DocumentSnapshot<dto_user.User>> _userStream;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      _userStream = FirebaseFirestore.instance
          .collection('users')
          .withConverter(
              fromFirestore: (snapshot, _) =>
                  dto_user.User.fromJson(snapshot.data()!),
              toFirestore: (user, _) => user.toJson())
          .doc(user!.email)
          .snapshots();
    }

    _loadData(); // Appel de la méthode lors de l'initialisation de l'écran

    String userEmail = user?.email ?? '';
    username = userEmail.split('@').first;

    if (mounted) {
      accelerometerEvents.listen((AccelerometerEvent event) {
        if (mounted) {
          DateTime currentTime = DateTime.now();
          if (currentTime.difference(_lastStepTime).inMilliseconds > 150) {
            detectSteps();
            _lastStepTime = currentTime;
          }
        }
      });

      userAccelerometerEvents.listen((UserAccelerometerEvent event) {
        if (mounted) {
          setState(() {
            _userAcceleration = <double>[event.x, event.y, event.z];
          });
        }
      });
    }
  }

  @override
  void dispose() {
    // Annuler les abonnements dans la méthode dispose
    //_accelerometerSubscription?.cancel();
    //_userAccelerometerSubscription?.cancel();
    _saveData();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // L'application passe à l'état "paused" ou "inactive", on enregistre donc les données
      _saveData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: _loading
          ? const SizedBox(
              width: 20.0,
              height: 20.0,
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(kSpacingS),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StreamBuilder<DocumentSnapshot<dto_user.User>>(
                          stream: _userStream,
                          builder: (BuildContext context,
                              AsyncSnapshot<DocumentSnapshot<dto_user.User>>
                                  snapshot) {
                            return ProfilButton(
                                imgName:
                                    snapshot.data?.data()?.profilePicture ??
                                        'default_avatar.png');
                          },
                        ),
                      ),
                      CardCustom(
                          padding: kSpacingXS,
                          margin: kSpacingXS,
                          child: SizedBox(
                            width: kCardWalletWidth,
                            height: kCardWalletHeight,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  size: kSizeIconWallet,
                                  color: kIconColor,
                                ),
                                const SizedBox(
                                  height: kSpacingXS,
                                ),
                                StreamBuilder(
                                  stream: _userStream,
                                  builder: (BuildContext context,
                                      AsyncSnapshot<
                                              DocumentSnapshot<dto_user.User>>
                                          snapshot) {
                                    return Expanded(
                                      child: Text(
                                        '${snapshot.data?.data()?.money}€',
                                        style: kTextBlackS,
                                        textAlign: TextAlign.center,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ))
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StreamBuilder<DocumentSnapshot<dto_user.User>>(
                      stream: _userStream,
                      builder: (BuildContext context,
                          AsyncSnapshot<DocumentSnapshot<dto_user.User>>
                              snapshot) {
                        if (snapshot.hasError ||
                            snapshot.connectionState ==
                                ConnectionState.waiting) {
                          return const Text(
                            'Hello !',
                            style: kTextGray,
                          );
                        }
                        return RichText(
                          text: TextSpan(
                            text: 'Hello, ',
                            style: kTextGray,
                            // Utilise le style par défaut pour le texte
                            children: <TextSpan>[
                              TextSpan(
                                text: '${snapshot.data?.data()?.username}!',
                                style: kTextBlack,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(
                    height: kVerticalPaddingL,
                  ),
                  CardCustom(
                    margin: kSpacingS,
                    padding: kSpacingS,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Progression du jour ',
                                style: kSubtitleS,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(
                                height: kVerticalPaddingS,
                              ),
                              StreamBuilder(
                                stream: _userStream,
                                builder: (BuildContext context,
                                    AsyncSnapshot<
                                            DocumentSnapshot<dto_user.User>>
                                        snapshot) {
                                  return Text(
                                    'Objectif quotidien: $_stepsCount / ${snapshot.data?.data()?.stepsGoal ?? kdefaultStepGoal}',
                                    style: kTextBlackS,
                                    textAlign: TextAlign.center,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: kVerticalPaddingS,
                  ),
                  StreamBuilder(
                    stream: _userStream,
                    builder: (BuildContext context,
                        AsyncSnapshot<DocumentSnapshot<dto_user.User>>
                            snapshot) {
                      return GaugeStep(
                        stepCount: _stepsCount,
                        stepGoal: snapshot.data?.data()?.stepsGoal ??
                            kdefaultStepGoal,
                      );
                    },
                  ),
                  _stepsUnclaimed >= kMinStepsForClaiming
                      ? GestureDetector(
                          onTap: () {
                            showDialogStepClaimed(context);
                            _claimSteps();
                          },
                          child: CardCustom(
                            padding: kSpacingXS,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  'Vous avez $_stepsUnclaimed pas à réclamer',
                                  style: kTextBlackXS,
                                ),
                                const Icon(
                                  Icons.arrow_forward,
                                  size: kSizeIconArrow,
                                  color: kIconColor,
                                ),
                              ],
                            ),
                          ),
                        )
                      : Container(),
                ],
              ),
            ),
    );
  }

  // Fonction pour afficher la fenêtre modale
  void showDialogStepClaimed(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Félicitation!'),
          content: Text(
              'Vous avez obtenu ${(_stepsUnclaimed * kConversionRate).toStringAsFixed(2)}€'),
          backgroundColor: kMainColor,
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Ferme la fenêtre modale
              },
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  void detectSteps() {
    // Utilisez les valeurs de l'accélération du téléphon pour détecter les pas.

    //Détection de pics sur l'axe X
    double xAcceleration = _userAcceleration[0];
    if (xAcceleration > _stepThreshold) {
      setState(() {
        _stepsCount++;
        _stepsUnclaimed++;
      });
    }
  }

  void _claimSteps() async {
    if (user != null && _stepsUnclaimed != 0) {
      _money = _money + (_stepsUnclaimed * kConversionRate);
      // Arrondir à deux chiffres après la virgule
      _money = double.parse(_money.toStringAsFixed(2));

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.email)
          .update({
        'money': _money,
        'stepsUnclaimed': 0
      }); //Mise à jour du portefeuille et remise à 0 du nombre de pas à claim
      setState(() {
        _stepsUnclaimed = 0;
      });
      try {
        // Référence au document de l'utilisateur dans la collection "users"
        DocumentReference<dto_user.User> userDocumentReference =
            FirebaseFirestore.instance
                .collection('users')
                .withConverter(
                    fromFirestore: (snapshot, _) =>
                        dto_user.User.fromJson(snapshot.data()!),
                    toFirestore: (user, _) => user.toJson())
                .doc(user!.email);

        // Référence à la sous-collection "Historique" du document de l'utilisateur
        CollectionReference<Map<String, dynamic>>
            historiqueCollectionReference =
            userDocumentReference.collection('Historique');

        // Effectuer la requête pour obtenir le document le plus récent
        QuerySnapshot<Map<String, dynamic>> querySnapshot =
            await historiqueCollectionReference
                .orderBy('date', descending: true)
                .limit(1)
                .get();

        // Vérifier si des documents ont été trouvés
        if (querySnapshot.docs.isNotEmpty) {
          // Récupérer le premier (et unique) document
          QueryDocumentSnapshot<Map<String, dynamic>> documentSnapshot =
              querySnapshot.docs.first;
          Timestamp? timestamp = documentSnapshot.get('date');

          if (timestamp != null) {
            DateTime date = timestamp.toDate();
            DateTime today = DateTime.now();

            int diff = today.difference(date).inDays;

            if (diff < 7) {
              CollectionReference<Map<String, dynamic>> historiqueCollection =
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(user!.email)
                      .collection('Historique');
              String documentId = documentSnapshot.id;

              switch (diff) {
                case 0:
                  historiqueCollection
                      .doc(documentId)
                      .update({'lu': _stepsCount});
                  break;
                case 1:
                  historiqueCollection
                      .doc(documentId)
                      .update({'ma': _stepsCount});
                  break;
                case 2:
                  historiqueCollection
                      .doc(documentId)
                      .update({'me': _stepsCount});
                  break;
                case 3:
                  historiqueCollection
                      .doc(documentId)
                      .update({'je': _stepsCount});
                  break;
                case 4:
                  historiqueCollection
                      .doc(documentId)
                      .update({'ve': _stepsCount});
                  break;
                case 5:
                  historiqueCollection
                      .doc(documentId)
                      .update({'sa': _stepsCount});
                  break;
                case 6:
                  historiqueCollection
                      .doc(documentId)
                      .update({'di': _stepsCount});
                  break;
              }
            } else {
              Timestamp lundi = premierjourtotimestamp();

              DateTime lundiDateTime = lundi.toDate();

              diff = DateTime.now().difference(lundiDateTime).inDays;
              dto_histo.HistoriquePas? defaultHistorique;
              switch (diff) {
                case 0:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: _stepsCount,
                    ma: 0,
                    me: 0,
                    je: 0,
                    ve: 0,
                    sa: 0,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 1:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: _stepsCount,
                    me: 0,
                    je: 0,
                    ve: 0,
                    sa: 0,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 2:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: 0,
                    me: _stepsCount,
                    je: 0,
                    ve: 0,
                    sa: 0,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 3:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: 0,
                    me: 0,
                    je: _stepsCount,
                    ve: 0,
                    sa: 0,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 4:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: 0,
                    me: 0,
                    je: 0,
                    ve: _stepsCount,
                    sa: 0,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 5:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: 0,
                    me: 0,
                    je: 0,
                    ve: 0,
                    sa: _stepsCount,
                    di: 0,
                    date: premierjourtotimestamp(),
                  );
                  break;
                case 6:
                  defaultHistorique = dto_histo.HistoriquePas(
                    lu: 0,
                    ma: 0,
                    me: 0,
                    je: 0,
                    ve: 0,
                    sa: 0,
                    di: _stepsCount,
                    date: premierjourtotimestamp(),
                  );
                  break;
              }

              DocumentReference<Map<String, dynamic>> dateref =
                  historiqueCollectionReference.doc(premierjourtostring());
              await dateref.set(defaultHistorique!.toJson());
            }
          }
        } else {
          // Aucun document trouvé
          print('Aucun document trouvé dans la sous-collection "Historique".');
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'ajout de l'utilisateur: $e");
        }
      }
    }
  }

  void _loadData() async {
    _loading = true;

    if (user != null) {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.email)
          .get();

      dto_user.User userData =
          dto_user.User.fromJson(userSnapshot.data() ?? {});

      setState(() {
        _stepsCount = userData.stepsCount;
        _stepsUnclaimed = userData.stepsUnclaimed;
        _money = userData.money;
      });
    }
    _loading = false;
  }

  void _saveData() async {
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.email)
          .update({
        'stepsCount': _stepsCount,
        'stepsUnclaimed': _stepsUnclaimed,
        'money': _money
      });
    }
  }

  String premierjourtostring() {
    // Obtenir le jour de la semaine (1 pour lundi, 7 pour dimanche)
    int jourDeLaSemaine = DateTime.now().weekday;

    // Calculer la différence entre le jour actuel et le premier jour (lundi)
    int difference = jourDeLaSemaine - DateTime.monday;

    // Soustraire la différence pour obtenir la date du premier jour de la semaine
    DateTime premierJour = DateTime.now().subtract(Duration(days: difference));

    // Formater la date au format "jj_mm_yy"
    String formattedDate =
        '${premierJour.day}_${premierJour.month}_${premierJour.year % 100}';

    return formattedDate;
  }

  Timestamp premierjourtotimestamp() {
    // Obtenir le jour de la semaine (1 pour lundi, 7 pour dimanche)
    int jourDeLaSemaine = DateTime.now().weekday;

    // Calculer la différence entre le jour actuel et le premier jour (lundi)
    int difference = jourDeLaSemaine - DateTime.monday;

    // Soustraire la différence pour obtenir la date du premier jour de la semaine
    DateTime premierJour = DateTime.now().subtract(Duration(days: difference));

    // Remettre l'heure à 00:00:00 pour obtenir le début du jour
    DateTime debutDuJour =
        DateTime(premierJour.year, premierJour.month, premierJour.day);

    // Créer un Timestamp à partir de la date
    return Timestamp.fromDate(debutDuJour);
  }
}
