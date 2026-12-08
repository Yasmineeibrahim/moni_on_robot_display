import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/widgets/wifi_field.dart';

class WifiView extends StatelessWidget {
  const WifiView({super.key});

  @override
  Widget build(BuildContext context) {
    final WifiBloc bloc = context.read<WifiBloc>();

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: DesignCanvas(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 60,
                left: -300,
                right: -300,
                child: BigTitle('WI-FI', fontSize: 360),
              ),
              Positioned(
                left: 60,
                right: 60,
                top: 400,
                child: Column(
                  children: [
                    Text(
                      'Robot Wi-Fi',
                      style: GoogleFonts.inter(
                        fontSize: 50,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'The robot will join this network.\nYour iPad must be on it too.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w300,
                        height: 1.2,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 40),
                    WifiField(
                      hint: 'Wi-Fi name',
                      onChanged: (v) => bloc.add(WifiNameChanged(v)),
                    ),
                    const SizedBox(height: 24),
                    WifiField(
                      hint: 'Password',
                      obscure: true,
                      onChanged: (v) => bloc.add(WifiPasswordChanged(v)),
                    ),
                    const SizedBox(height: 40),
                    RedButton(
                      text: 'Send to Robot →',
                      width: 378,
                      onTap: () => bloc.add(const WifiSubmitted()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
