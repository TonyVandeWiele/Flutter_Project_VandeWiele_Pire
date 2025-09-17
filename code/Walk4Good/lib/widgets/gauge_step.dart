import 'package:flutter/material.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/style/others.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class GaugeStep extends StatelessWidget {
  final int stepCount;
  final int stepGoal;

  const GaugeStep ({super.key, required this.stepCount, required this.stepGoal});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SfRadialGauge(
        enableLoadingAnimation: true,
        animationDuration: kGaugeAnimationDuration,
        axes: <RadialAxis>[
          RadialAxis(
            minimum: 0,
            maximum: stepGoal.toDouble(),
            pointers: <GaugePointer>[
              RangePointer(value: stepCount.toDouble(), enableAnimation: true,),
            ],
            annotations: <GaugeAnnotation>[
              GaugeAnnotation(
                  widget: Column(
                    mainAxisAlignment: MainAxisAlignment.center, // Align en haut
                    children: [
                      Text(
                        '$stepCount PAS',
                        style: kGaugeText,
                      ),
                      const Text(
                        'Aujourdhui',
                        style: kSubtitle,
                      ),
                    ],
                  ),
                  angle: 90,
                  positionFactor: 0.5)
            ],
            //ranges: [GaugeRange(startValue: 0, endValue: 50)],
          )
        ],
      ),
    );
  }
}
