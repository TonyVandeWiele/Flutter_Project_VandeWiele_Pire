import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:Walk4Good/screens/donation_screen.dart';
import 'package:Walk4Good/screens/home_screen.dart';
import 'package:Walk4Good/screens/stat_screen.dart';

import '../style/colors.dart';


class ScreenContoller extends StatefulWidget {
  const ScreenContoller({Key? key}) : super(key: key);

  @override
  State<ScreenContoller> createState() => _ScreenContollerState();
}

class _ScreenContollerState extends State<ScreenContoller> {
  int _selectedIndex = 1;
  final _pageController = PageController(initialPage: 1);

  final List<Widget> _pages = [
    const StatScreen(),
    const HomeScreen(),
    const DonationScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return Scaffold(
      backgroundColor: kMainColor,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.tealAccent], // Couleurs du dégradé
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          children: _pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _navigateBottomBar,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wallet_giftcard),
            label: 'Don',
          ),
        ],
      ),
    );
  }

  void _navigateBottomBar(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.animateToPage(_selectedIndex,
          duration: const Duration(milliseconds: 200), curve: Curves.linear);
      if (kDebugMode) {
        print(index);
      }
    });
  }
}
