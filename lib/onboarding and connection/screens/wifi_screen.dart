import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/loading_screen.dart';

/// Asks for the Wi-Fi the robot should join. The details are sent to the
/// robot over Bluetooth on the next screen.
class WifiScreen extends StatelessWidget {
  final String robotId;

  const WifiScreen({super.key, required this.robotId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WifiBloc(),
      child: BlocListener<WifiBloc, WifiState>(
        listenWhen: (_, current) => current.status == WifiStatus.submitted,
        listener: (context, state) {
          FocusScope.of(context).unfocus();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LoadingScreen(
                robotId: robotId,
                ssid: state.ssid.trim(),
                password: state.password,
              ),
            ),
          );
        },
        child: const _WifiView(),
      ),
    );
  }
}

class _WifiView extends StatelessWidget {
  const _WifiView();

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
                    _Field(
                      hint: 'Wi-Fi name',
                      onChanged: (v) => bloc.add(WifiNameChanged(v)),
                    ),
                    const SizedBox(height: 24),
                    _Field(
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

class _Field extends StatelessWidget {
  final String hint;
  final bool obscure;
  final ValueChanged<String> onChanged;

  const _Field({
    required this.hint,
    required this.onChanged,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: onChanged,
      style: GoogleFonts.inter(
        fontSize: 30,
        fontWeight: FontWeight.w500,
        color: AppColors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          fontSize: 30,
          color: AppColors.borderGrey,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.borderGrey, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.red, width: 2),
        ),
      ),
    );
  }
}
