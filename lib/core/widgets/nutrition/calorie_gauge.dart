import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/theme/app_colors.dart';

class CalorieGauge extends StatelessWidget {
  final int consumedCalories;
  final int totalCalories;

  const CalorieGauge({
    super.key,
    required this.consumedCalories,
    required this.totalCalories,
  });

  @override
  Widget build(BuildContext context) {
    const int totalSegments = 22;

    final progress =
        (consumedCalories / totalCalories)
            .clamp(0.0, 1.0);

    final activeSegments =
        (progress * totalSegments).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale =
            constraints.maxWidth / 360;

        final radius = 128 * scale;

        return SizedBox(
          height: 185 * scale,

          child: Stack(
            alignment: Alignment.center,

            children: [
              SizedBox(
                width: 360 * scale,
                height: 360 * scale,

                child: Stack(
                  children: List.generate(
                    totalSegments,
                    (index) {
                      final angle =
                          pi +
                          (index *
                              (pi /
                                  (totalSegments - 1)));

                      final centerX =
                          180 * scale;

                      final centerY =
                          180 * scale;

                      final x =
                          centerX +
                          radius * cos(angle);

                      final y =
                          centerY +
                          radius * sin(angle);

                      final isActive =
                          index < activeSegments;

                      return Positioned(
                        left:
                            x -
                            (9 * scale),

                        top:
                            y -
                            (36 * scale),

                        child: Transform.rotate(
                          angle:
                              angle + pi / 2,

                          child: ClipPath(
                            clipper:
                                SegmentShapeClipper(),

                            child: Container(
                              width:
                                  18 * scale,

                              height:
                                  50 * scale,

                              decoration:
                                  BoxDecoration(
                                    color:
                                        isActive
                                        ? Color.lerp(
                                            const Color(
                                              0xFF60A5FA,
                                            ),

                                            const Color(
                                              0xFF22D3EE,
                                            ),

                                            /// GLOBAL GRADIENT
                                            x /
                                                (360 *
                                                    scale),
                                          )
                                        : const Color(
                                            0xFFF5F5F5,
                                          ),
                                  ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Positioned(
                bottom: 35 * scale,

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [
                    Text(
                      'REMAINING',

                      style: TextStyle(
                        fontSize:
                            12 * scale,

                        color:
                            AppColors
                                .textDarkMuted,
                      ),
                    ),

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,

                      children: [
                        Text(
                          '$consumedCalories/',

                          style: TextStyle(
                            fontSize:
                                24 * scale,

                            fontWeight:
                                FontWeight.w600,

                            fontFamily:
                                'ClashDisplay',

                            color:
                                AppColors
                                    .textPrimary,
                          ),
                        ),

                        Padding(
                          padding:
                              EdgeInsets.only(
                                bottom:
                                    6 * scale,
                              ),

                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '$totalCalories ',

                                  style:
                                      TextStyle(
                                        fontSize:
                                            16 *
                                            scale,

                                        color:
                                            AppColors
                                                .textSecondary,

                                        fontWeight:
                                            FontWeight.w600,

                                        fontFamily:
                                            'ClashDisplay',
                                      ),
                                ),

                                TextSpan(
                                  text: 'Cal',

                                  style:
                                      TextStyle(
                                        fontSize:
                                            14 *
                                            scale,

                                        color:
                                            AppColors
                                                .textSecondary,

                                        fontWeight:
                                            FontWeight.w500,

                                        fontFamily:
                                            'ClashDisplay',
                                      ),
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
            ],
          ),
        );
      },
    );
  }
}

class SegmentShapeClipper
    extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    const topRadius = 8.0;
    const bottomRadius = 5.0;

    final topWidth = size.width;

    final bottomWidth =
        size.width * 0.65;

    final leftTop =
        (size.width - topWidth) / 2;

    final rightTop =
        leftTop + topWidth;

    final leftBottom =
        (size.width - bottomWidth) / 2;

    final rightBottom =
        leftBottom + bottomWidth;

    path.moveTo(
      leftTop + topRadius,
      0,
    );

    path.quadraticBezierTo(
      leftTop,
      0,
      leftTop,
      topRadius,
    );

    path.lineTo(
      leftBottom,
      size.height - bottomRadius,
    );

    path.quadraticBezierTo(
      leftBottom,
      size.height,
      leftBottom + bottomRadius,
      size.height,
    );

    path.lineTo(
      rightBottom - bottomRadius,
      size.height,
    );

    path.quadraticBezierTo(
      rightBottom,
      size.height,
      rightBottom,
      size.height - bottomRadius,
    );

    path.lineTo(
      rightTop,
      topRadius,
    );

    path.quadraticBezierTo(
      rightTop,
      0,
      rightTop - topRadius,
      0,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}