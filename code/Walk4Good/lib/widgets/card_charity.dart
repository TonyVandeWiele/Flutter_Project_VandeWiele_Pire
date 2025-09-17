import 'package:flutter/material.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/spacings.dart';

class CardCharity extends StatelessWidget {
  final String name;
  final String cause;
  final String location;
  final String score;
  final Function onTap;

  const CardCharity({
    super.key,
    required this.name,
    required this.cause,
    required this.location,
    required this.score,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: kElevation,
      margin: const EdgeInsets.all(kSpacingS),
      child: Container(
        padding: const EdgeInsets.all(kSpacing),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(kBorderRadius),
          image: const DecorationImage(
            image: AssetImage('assets/img/img_3.png'),
            opacity: kCardOpacityBackground,
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: kCardTitle,
                  ),
                ),
                _buildScoreProgressBar(),
              ],
            ),
            const SizedBox(height: kSpacingXS),
            Padding(
              padding: const EdgeInsets.only(left: kHorizontalPaddingS),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cause,
                          style: kCardSubtitle,
                        ),
                        Text(
                          location,
                          style: kCardSubtitleOpacity,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      onTap();
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(kBorderRadius),
                        color: Colors.black.withOpacity(0.8),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(kCardDonateButtonPadding),
                        child: Text(
                          "Détails",
                          style: kCardDonateButton,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreProgressBar() {
    double progress = double.parse(score) / 100.0;
    return Column(
      children: [
        Text('Score: $score/100', style: kCardScore),
        SizedBox(
          height: 2,
          width: 100,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300], // Couleur de fond
            valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.blue), // Couleur de progression
          ),
        ),
      ],
    );
  }
}

class CardStyles {
  static const double elevation = 4.0;
  static const double margin = 10.0;
  static const double borderRadius = 10.0;
  static const double padding = 16.0;
  static const double titleFontSize = 18.0;
  static const double subtitleFontSize = 16.0;
  static const double spacing = 8.0;
}
