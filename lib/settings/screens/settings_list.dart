import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/layout/illustrated_list.dart';
import 'package:moni_on_robot_display/settings/cubits/settings_cubit.dart';
import 'package:moni_on_robot_display/settings/cubits/settings_state.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit()..load(),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) => IllustratedList(
          image: 'lib/assets/settings/image 66.png',
          imageWidth: 400,
          heading: 'Connection',
          count: state.hasRobot ? 'Robot saved' : 'No robot',
          items: [
            ('Robot IP', state.hasRobot ? state.ip : 'Not connected'),
            ('Port', state.hasRobot ? '${state.port}' : '-'),
          ],
        ),
      ),
    );
  }
}
