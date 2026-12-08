import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/live_gauge/cubit/live_gauge_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/live_gauge/cubit/live_gauge_state.dart';
import 'package:moni_on_robot_display/painters/gauge_arc_painter.dart';

class LiveGauge extends StatelessWidget {
  const LiveGauge({super.key});

  static const double size = 720;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LiveGaugeCubit(),
      child: RepaintBoundary(
        child: BlocBuilder<LiveGaugeCubit, LiveGaugeState>(
          builder: (context, state) {
            return Transform.rotate(
              angle: state.sway,
              child: SizedBox(
                width: size,
                height: size,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: const Size(size, size),
                      painter: GaugeArcPainter(
                        radius: LiveGaugeState.arcRadius,
                        glow: state.glow,
                      ),
                    ),
                    for (final GaugeTick tick in state.ticks)
                      Transform.rotate(
                        angle: tick.angle,
                        child: SizedBox(
                          width: size,
                          height: size,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: size / 2 + tick.radius,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Opacity(
                                opacity: tick.brightness,
                                child: Container(
                                  width: tick.length,
                                  height: tick.thickness,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    border: Border.all(
                                      color: AppColors.red,
                                      width: tick.thickness * 0.32,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                        tick.thickness / 2),
                                    boxShadow: [
                                      const BoxShadow(
                                        color: AppColors.red,
                                        blurRadius: 5,
                                        spreadRadius: 1,
                                      ),
                                      BoxShadow(
                                        color: AppColors.red
                                            .withValues(alpha: 0.6),
                                        blurRadius: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
