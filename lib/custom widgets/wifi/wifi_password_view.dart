import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/red_button.dart';
import 'package:moni_on_robot_display/custom widgets/wifi/wifi_field.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_cubit.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_state.dart';

/// Step 5: the password (skipped for open networks) and the Connect button.
/// For "Other network..." the name is typed here too.
class WifiPasswordView extends StatelessWidget {
  const WifiPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final WifiSetupCubit cubit = context.read<WifiSetupCubit>();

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
                child: BlocBuilder<WifiSetupCubit, WifiSetupState>(
                  builder: (context, state) => Column(
                    children: [
                      Text(
                        state.customNetwork ? 'Other network' : state.ssid,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 50,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.needsPassword
                            ? 'Type the password of this network.'
                            : 'This network is open. No password needed.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 26,
                          fontWeight: FontWeight.w300,
                          height: 1.2,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (state.customNetwork) ...[
                        WifiField(
                          hint: 'Wi-Fi name',
                          onChanged: cubit.ssidChanged,
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (state.needsPassword)
                        WifiField(
                          hint: 'Password',
                          obscure: !state.showPassword,
                          onChanged: cubit.passwordChanged,
                          suffix: IconButton(
                            icon: Icon(
                              state.showPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 32,
                              color: AppColors.textDark,
                            ),
                            onPressed: cubit.toggleShowPassword,
                          ),
                        ),
                      if (state.error.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          state.error,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            height: 1.2,
                            color: AppColors.red,
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                      Opacity(
                        opacity: state.canJoin ? 1 : 0.4,
                        child: RedButton(
                          text: 'Connect →',
                          width: 378,
                          onTap: state.canJoin
                              ? () {
                                  FocusScope.of(context).unfocus();
                                  cubit.join();
                                }
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      BorderedButton(
                        text: 'Back',
                        width: 378,
                        onTap: cubit.backToNetworks,
                      ),
                    ],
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
