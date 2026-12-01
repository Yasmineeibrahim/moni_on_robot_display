import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/loading.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_state.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoadingBloc()..add(const LoadingStarted()),
      child: BlocListener<LoadingBloc, LoadingState>(
        listener: (context, state) {
          if (state != LoadingState.done) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
                builder: (context) => const ScanningConfirmation()),
          );
        },
        child: const _LoadingView(),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          // red glow top right
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1, -1),
                  radius: 0.9,
                  colors: [Color(0x33E3141B), Color(0x00E3141B)],
                ),
              ),
            ),
          ),

          // red glow left
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-1, 0.1),
                  radius: 0.7,
                  colors: [Color(0x26E3141B), Color(0x00E3141B)],
                ),
              ),
            ),
          ),

          // rings + robot
          const Positioned(
            top: 160,
            left: 0,
            right: 0,
            child: Center(child: LoadingRings()),
          ),

          // big LOADING title (wider than the screen on purpose)
          Positioned(
            top: 790,
            left: -300,
            right: -300,
            child: Text(
              'LOADING',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.inter(
                fontSize: 204,
                fontWeight: FontWeight.w900,
                height: 1,
                letterSpacing: -5,
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),

          Positioned(
            top: 1000,
            left: 0,
            right: 0,
            child: Text(
              'Connecting you...',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 46,
                fontWeight: FontWeight.w200,
                letterSpacing: 2,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
