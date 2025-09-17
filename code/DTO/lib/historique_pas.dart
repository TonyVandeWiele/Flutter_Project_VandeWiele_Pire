import 'package:cloud_firestore/cloud_firestore.dart';

class HistoriquePas {
  final int lu;
  final int ma;
  final int me;
  final int je;
  final int ve;
  final int sa;
  final int di;
  final Timestamp date;

  const HistoriquePas({
    required this.lu,
    required this.ma,
    required this.me,
    required this.je,
    required this.ve,
    required this.sa,
    required this.di,
    required this.date,
  });

  factory HistoriquePas.fromJson(Map<String, dynamic> json) {
    return HistoriquePas(
      lu: json['lu'],
      ma: json['ma'],
      me: json['me'],
      je: json['je'],
      ve: json['ve'],
      sa: json['sa'],
      di: json['di'],
      date: json['date'],
    );
  }

  Map<String, Object?> toJson() {
    return {
      'lu': lu,
      'ma': ma,
      'me': me,
      'je': je,
      've': ve,
      'sa': sa,
      'di': di,
      'date': date,
    };
  }
}
