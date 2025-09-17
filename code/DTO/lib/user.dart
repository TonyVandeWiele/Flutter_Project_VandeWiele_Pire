import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String uid;
  final String username;
  final String profilePicture;
  final int stepsUnclaimed;
  final int stepsCount;
  final int stepsGoal;
  final Timestamp registrationDate;
  final Timestamp lastConnectionDate;
  final double money;

  const User({
    required this.uid,
    required this.stepsUnclaimed,
    required this.stepsCount,
    required this.stepsGoal,
    required this.username,
    required this.profilePicture,
    required this.registrationDate,
    required this.lastConnectionDate,
    required this.money
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'],
      username: json['username'],
      profilePicture: json['profilePicture'],
        stepsUnclaimed: json['stepsUnclaimed'],
      stepsCount: json['stepsCount'],
      stepsGoal: json['stepsGoal'],
      registrationDate: json['registrationDate'],
      lastConnectionDate: json['lastConnectionDate'],
        money : json['money']
    );
  }

  Map<String, Object?> toJson() {
    return {
      'uid': uid,
      'username': username,
      'profilePicture': profilePicture,
      'stepsCount': stepsCount,
      'stepsGoal': stepsGoal,
      'registrationDate': registrationDate,
      'lastConnectionDate': lastConnectionDate,
      'stepsUnclaimed': stepsUnclaimed,
      'money' : money
    };
  }
}
