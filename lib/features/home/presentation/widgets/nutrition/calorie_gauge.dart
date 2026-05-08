import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class CalorieGauge extends StatelessWidget {
  const CalorieGauge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,

      child: OverflowBox(
        alignment: Alignment.topCenter,

        minHeight: 400,
        maxHeight: 400,

        child: ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 0.52,

            child: SizedBox(
              height: 400,

              child: SfRadialGauge(
                axes: [
                  RadialAxis(
                    minimum: 0,
                    maximum: 1600,

                    startAngle: 180,
                    endAngle: 0,

                    showTicks: false,
                    showLabels: false,

                    axisLineStyle: const AxisLineStyle(
                      thickness: 55,
                      color: Color(0xFFFAFAFA),
                    ),

                    pointers: [
                      RangePointer(
                        value: 1474,
                        width: 55,
                        cornerStyle: CornerStyle.bothFlat,

                        gradient: const SweepGradient(
                          startAngle: 3.14,
                          endAngle: 6.28,
                          colors: [Color(0xFF60A5FA), Color(0xFF22D3EE)],
                        ),
                      ),
                    ],

                    annotations: [
                      GaugeAnnotation(
                        angle: 90,
                        positionFactor: 0,

                        widget: Transform.translate(
                          offset: const Offset(0, -20),

                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text(
                                'REMAINING',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textDarkMuted,
                                ),
                              ),

                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,

                                children: [
                                  Text(
                                    '1474/',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontFamily: 'ClashDisplay',
                                    ),
                                  ),

                                  Text(
                                    '1600 Cal',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      fontFamily: 'ClashDisplay',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
