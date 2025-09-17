import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:d_chart/commons/data_model.dart';
import 'package:dto/user.dart' as dto_user;
import 'package:dto/historique_pas.dart' as dto_histo;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';


class _BarChart extends StatefulWidget {
  const _BarChart();

  @override
  _BarChartState createState() => _BarChartState();
}

class _BarChartState extends State<_BarChart> {
  late List<TimeData> timeList;

  late final User? user;
  late final Stream<DocumentSnapshot<dto_histo.HistoriquePas>> _histostream;

  @override
  void initState() {
    super.initState();
    fetchDataFromFirestore();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<dto_histo.HistoriquePas>>(
      stream: _histostream,
      builder: (BuildContext context,
          AsyncSnapshot<DocumentSnapshot<dto_histo.HistoriquePas>> snapshot) {
        List<BarChartGroupData> barGroup;
        return BarChart(
          BarChartData(
            barTouchData: barTouchData,
            titlesData: titlesData,
            borderData: borderData,
            barGroups: barGroup =[
              BarChartGroupData(
                x: 0,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.lu ?? 0).toDouble(),
                    gradient: _barsGradient,
                  ),
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 1,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.ma ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 2,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.me ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 3,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.je ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 4,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.ve ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 5,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.sa ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
              BarChartGroupData(
                x: 6,
                barRods: [
                  BarChartRodData(
                    toY: (snapshot.data?.data()?.di ?? 0).toDouble(),
                    gradient: _barsGradient,
                  )
                ],
                showingTooltipIndicators: [0],
              ),
            ],
            gridData: const FlGridData(show: false),
            alignment: BarChartAlignment.spaceAround,
            maxY: 6000,
          ),
        );
      }
    );
  }

  BarTouchData get barTouchData => BarTouchData(
    enabled: false,
    touchTooltipData: BarTouchTooltipData(
      tooltipBgColor: Colors.transparent,
      tooltipPadding: EdgeInsets.zero,
      tooltipMargin: 8,
      getTooltipItem: (
          BarChartGroupData group,
          int groupIndex,
          BarChartRodData rod,
          int rodIndex,
          ) {
        return BarTooltipItem(
          rod.toY.round().toString(),
          const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        );
      },
    ),
  );

  Widget getTitles(double value, TitleMeta meta) {
    const style = TextStyle(
      color: Colors.blueGrey,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );
    String text;
    switch (value.toInt()) {
      case 0:
        text = 'Lu';
        break;
      case 1:
        text = 'Ma';
        break;
      case 2:
        text = 'Me';
        break;
      case 3:
        text = 'Je';
        break;
      case 4:
        text = 'Ve';
        break;
      case 5:
        text = 'Sa';
        break;
      case 6:
        text = 'Di';
        break;
      default:
        text = '';
        break;
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 4,
      child: Text(text, style: style),
    );
  }

  FlTitlesData get titlesData => FlTitlesData(
    show: true,
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 30,
        getTitlesWidget: getTitles,
      ),
    ),
    leftTitles: const AxisTitles(
      sideTitles: SideTitles(showTitles: false),
    ),
    topTitles: const AxisTitles(
      sideTitles: SideTitles(showTitles: false),
    ),
    rightTitles: const AxisTitles(
      sideTitles: SideTitles(showTitles: false),
    ),
  );

  FlBorderData get borderData => FlBorderData(
    show: false,
  );

  LinearGradient get _barsGradient => const LinearGradient(
    colors: [
      Colors.blue,
      Colors.cyan,
      Colors.blueGrey,
    ],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  Future<void> fetchDataFromFirestore() async {
    user = FirebaseAuth.instance.currentUser;

    if(user != null){
      DocumentReference<dto_user.User> userDocument = FirebaseFirestore.instance
          .collection('users')
          .withConverter(
          fromFirestore: (snapshot, _) =>
              dto_user.User.fromJson(snapshot.data()!),
          toFirestore: (user, _) => user.toJson())
          .doc(user!.email);

      _histostream = userDocument.collection('Historique')
      .withConverter(
          fromFirestore: (snapshot, _) =>
              dto_histo.HistoriquePas.fromJson(snapshot.data()!),
          toFirestore: (histo, _) => histo.toJson())
          .doc(premierjourtostring()).snapshots();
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
    String formattedDate = '${premierJour.day}_${premierJour.month}_${premierJour.year % 100}';

    return formattedDate;
  }
}

class BarChartSample3 extends StatefulWidget {
  const BarChartSample3({super.key});

  @override
  State<StatefulWidget> createState() => BarChartSample3State();
}

class BarChartSample3State extends State<BarChartSample3> {
  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: 1.6,
      child: _BarChart(),
    );
  }
}
