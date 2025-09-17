import 'package:flutter/material.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';


class CardCustom extends StatelessWidget {
  final Widget child;
  final double margin;
  final double padding;
  final String imagePath;

  const CardCustom({super.key,
    required this.child,
    this.margin = 0,
    this.padding = 0,
    this.imagePath = "",
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: kElevation,
      margin: EdgeInsets.all(margin),
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(kBorderRadiusS),
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.tealAccent],
            // Couleurs du dégradé
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          image: imagePath.isNotEmpty ? DecorationImage(
            image: AssetImage(imagePath),
            opacity: kCardOpacityBackground,
            fit: BoxFit.cover,
          ) : null,
        ),
        child: child
      ),
    );
  }
}