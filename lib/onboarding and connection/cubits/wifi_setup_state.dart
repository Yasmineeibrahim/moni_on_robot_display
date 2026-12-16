import 'package:moni_on_robot_display/models/wifi_network.dart';

enum WifiSetupStep {
  searching,

  networks,

  password,

  joining,

  connected,

  failed,
}

class WifiSetupState {
  final WifiSetupStep step;
  final List<WifiNetwork> networks;

  final String ssid;
  final bool needsPassword;

  final bool customNetwork;
  final String password;
  final bool showPassword;

  final String progress;

  final String hint;

  final String error;

  final String failure;

  final String baseUrl;

  const WifiSetupState({
    this.step = WifiSetupStep.searching,
    this.networks = const [],
    this.ssid = '',
    this.needsPassword = true,
    this.customNetwork = false,
    this.password = '',
    this.showPassword = false,
    this.progress = 'Looking for your robot...',
    this.hint = '',
    this.error = '',
    this.failure = '',
    this.baseUrl = '',
  });

  bool get canJoin =>
      ssid.trim().isNotEmpty && (!needsPassword || password.isNotEmpty);

  WifiSetupState copyWith({
    WifiSetupStep? step,
    List<WifiNetwork>? networks,
    String? ssid,
    bool? needsPassword,
    bool? customNetwork,
    String? password,
    bool? showPassword,
    String? progress,
    String? hint,
    String? error,
    String? failure,
    String? baseUrl,
  }) {
    return WifiSetupState(
      step: step ?? this.step,
      networks: networks ?? this.networks,
      ssid: ssid ?? this.ssid,
      needsPassword: needsPassword ?? this.needsPassword,
      customNetwork: customNetwork ?? this.customNetwork,
      password: password ?? this.password,
      showPassword: showPassword ?? this.showPassword,
      progress: progress ?? this.progress,
      hint: hint ?? this.hint,
      error: error ?? this.error,
      failure: failure ?? this.failure,
      baseUrl: baseUrl ?? this.baseUrl,
    );
  }
}
