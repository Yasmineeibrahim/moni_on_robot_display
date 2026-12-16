import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/code_input/widget/code_input.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/red_button.dart';
import 'package:moni_on_robot_display/custom widgets/robot_id_tag/widget/robot_id_tag.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_state.dart';

class ConnectView extends StatelessWidget {
  static const double designWidth = 834;
  static const double designHeight = 1194;

  const ConnectView({super.key});

  @override
  Widget build(BuildContext context) {
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Transform.translate(
          offset: Offset(0, -keyboard),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(1, -1),
                    radius: 0.75,
                    colors: [Color(0x40E3141B), Color(0x00E3141B)],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-1, 0.6),
                    radius: 0.6,
                    colors: [Color(0x1CE3141B), Color(0x00E3141B)],
                  ),
                ),
              ),
              SafeArea(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: ConnectView.designWidth,
                    height: ConnectView.designHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          top: 37,
                          left: -286,
                          right: -314,
                          child: Text(
                            'CONNECT',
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
                          left: -490,
                          top: 177,
                          width: 1163,
                          child: Image.asset('lib/assets/onboarding/connect-image-2.png'),
                        ),
                        const Positioned(
                            left: 436, top: 425, child: RobotIdTag()),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 22,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Enter Your Robot Number',
                                style: GoogleFonts.inter(
                                  fontSize: 50,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                  color: AppColors.black,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 12, bottom: 40),
                                child: Text(
                                  'Enter the ID number located at the back of the robot',
                                  style: GoogleFonts.inter(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w300,
                                    height: 1.2,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                              CodeInput(
                                length: ConnectState.idLength,
                                initialText:
                                    context.read<ConnectBloc>().state.robotId,
                                onChanged: (id) => context
                                    .read<ConnectBloc>()
                                    .add(ConnectIdChanged(id)),
                              ),
                              const SizedBox(height: 50),
                              RedButton(
                                  text: 'Connect →',
                                  width: 378,
                                  onTap: () => context
                                      .read<ConnectBloc>()
                                      .add(const ConnectSubmitted())),
                              const SizedBox(height: 22),
                              GestureDetector(
                                onTap: () => context
                                    .read<ConnectBloc>()
                                    .add(const ConnectBluetoothRequested()),
                                child: Text(
                                  "Set up the robot's Wi-Fi",
                                  style: GoogleFonts.inter(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.red,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
