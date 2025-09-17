# Documentation

## 📁 Présentation des Principaux Dossiers

L'application a été structuré de la manière suivante :

- **projet-d-examen-2324-vandewiele_gourmet**
 - **code**
    - **DTO**
      - **lib**
        - user.dart
        - dto.dart
        - historique_pas.dart
   - **Walk4Good**
    - assets
      - img
    - lib
      - **screens**
        - donation_screen.dart
        - home_screen.dart
        - profile_screen.dart
        - screen_controller.dart
        - sign_in_screen.dart
        - stat_screen.dart
        - welcome_screen.dart
      - **style**
        - colors.dart
        - fonts.dart
        - others.dart
        - spacings.dart
      - **widgets**
        - card_charity
        - card_custom.dart
        - gauge_step.dart
        - profil_button.dart
        - bar_chart.dart
        - dialog_charity
     - main.dart
    - readme.md




## 🚀 Présentation de l'Application

Walk4Good est une application mobile novatrice qui transforme la marche quotidienne en une action charitable. Inspirée par des applications à succès comme Weward et Impact, notre application vise à motiver les utilisateurs à marcher pour accumuler des points convertibles en dons pour des œuvres caritatives. Accessible à tous, elle offre une expérience engageante à tout personne disposant d'un smartphone.

## 🌐 Étude de l'Existant

Impact est une application développé en Inde qui compte plus 1 million de téléchargement sur le play store. Il s'agit d'une application de compteur de pas et de suivi de distance qui mesure vos marche, vos jogging, vos course à pied, voq calories et qui contribue à la communauté en réalisant des dons grace au nombre de pas des utilisateurs. 

Voici une étude comparative de l'applications Impact qui met en lumière leurs forces et faiblesses. 

| **Applications** | **Forces**                                   | **Faiblesses**                           |
|-------------------|----------------------------------------------|------------------------------------------|
| **Impact**        | Système de récompenses attractif.            | Manque de transparence dans la redistribution des dons. |
|                   | Large communauté d'utilisateurs.             | Limitations dans la variété des œuvres caritatives proposés.|
|                   | Interface conviviale et intuitive.           | |











## 🎯 Public Cible

Walk4Good s'adressera à toute personne souhaitant allier activité physique et engagement social. L'interface conviviale et les
fonctionnalités adaptées à tous les niveaux d'utilisateurs garantiront une expérience enrichissante et engageante.

## 📋 Fonctionnalités

En tant que nouvel utilisateur, je veux pouvoir créer mon compte

En tant qu'utilisateur, je souhaite visualiser la progression de mon objectif de pas quotidien. 

En tant qu'utilisateur, je veux consulter la liste des associations et des événements caritatifs en cours, pour choisir où diriger mes dons.

En tant qu'utilisateur, je veux pouvoir visualiser mon historique de pas réalisé chaque semaine pour suivre mes performances au fil du temps.

En tant qu'utilisateur, je veux personnaliser mon profil en ajoutant une photo et un pseudonyme pour rendre mon expérience unique.

**Fonctionnalités Supplémentaires Imaginées**

  *Défis Communautaires*: Participez à des défis collectifs pour atteindre des objectifs de pas ensemble.
  
  *Récompenses*: Gagnez des badges et des récompenses spéciales en fonction de vos marche.
  
  *Partage Social*: Partagez vos réalisations et dons sur les médias sociaux pour inspirer d'autres à rejoindre la cause.

## 📈 État d'Avancement

:tada: Création du projet + Création 1er page avec gauge 26-11-23 20:32

<img src=https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet/assets/60435441/94c5e03f-27df-4ed8-af2f-5e0548aebbc9 width="360" height="749">


:sparkles: Mise en place de la navigation entre les pages 06-12-23 21:16


:sparkles: Ajout de la page de connexion + Configuration de Firebase Authentication 09-12-23 14:56

<img src=https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet/assets/60435441/8149e346-8a61-42c3-ba64-d56bc7e6f6b1 width="360" height="749">


:sparkles: Amélioration Graphique de l'application en générale + Configuration de Firebase DataBase 14-12-23 22:55

:sparkles: Ajout de Fonctionnalité de modification du profil (pseudo + objectif) 18-01-24 12:58

<img src=https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet/assets/60435441/c32be0b5-fd1d-47ce-9efe-af974dda565c width="360" height="749">


:sparkles: Ajout de la liste des associations + Implémentation du portefeuille 20-01-24 01:40

<img src=https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet/assets/60435441/7a7b26ab-7539-45e3-b45d-63d9f418e4db width="360" height="749">


:bug: Bug Mineure Fixe 20-01-24 13:55

:art: Modification du Logo et Nom de l'app 21-01-24 01:11

:zap: Correction des warnings

:sparkles: Ajout de la fonctionnalité de donation

<img src=https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet/assets/60435441/b5eb31e4-0060-42e4-9f6a-dff40370299a width="360" height="749">


:sparkles: Ajout de l'historique des pas



## ⚙️ Compilation de l'Application

Prérequis pour la Compilation :


Avant de compiler l'application, assurez-vous d'avoir installé les éléments suivants sur votre machine de développement :

Flutter (3.16.8) : Framework de développement d'applications multiplateformes.

Dart (3.2.5) : Langage de programmation utilisé par Flutter.

IDE Flutter : Un éditeur de code compatible avec Flutter, tel que IntelliJ Idea.

Emulateur ou Périphérique Physique : Pour exécuter l'application mobile.


Étapes de Compilation :

1. Cloner le répertoire GitHub : https://github.com/trans-dam-2023-2024/projet-d-examen-2324-vandewiele_gourmet.git
2. Accéder au Répertoire du Projet
3. Installer les Dépendances du projet avec la commande : flutter pub get
4. Créer un fichier key.env et y ajouter votre clé API provenant de https://charity-navigator.stellate.io.
5. Effectuer la liaison avec Firebase :
   - Créer un projet Firebase sur https://console.firebase.google.com/.
   - Associer votre application Flutter à ce projet Firebase.
6. Démarrer l'application en utilisant la commande : flutter run ou en cliquant sur le bouton "run" de votre IDE Flutter.

          


