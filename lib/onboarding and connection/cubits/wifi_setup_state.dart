import 'package:moni_on_robot_display/models/wifi_network.dart';

enum WifiSetupStep {
  /// Looking for the robot over Bluetooth and reading its networks.
  searching,

  /// Choosing a network from the list.
  networks,

  /// Typing the password (or the name too, for "Other network").
  password,

  /// The robot is joining the network.
  joining,

  /// The robot is on the Wi-Fi ([WifiSetupState.baseUrl] is set).
  connected,

  /// Nothing more can be done here ([WifiSetupState.failure] says why).
  failed,
}

class WifiSetupState {
  final WifiSetupStep step;
  final List<WifiNetwork> networks;

  /// The network being joined.
  final String ssid;
  final bool needsPassword;

  /// True when the name is typed by hand ("Other network...").
  final bool customNetwork;
  final String password;
  final bool showPassword;

  /// What the loading screen says while searching or joining.
  final String progress;

  /// Extra line under the loading message (why Bluetooth setup is needed).
  final String hint;

  /// Shown on the password step after a failed attempt (the user can retry).
  final String error;

  /// Why the setup cannot go on (when [step] is failed).
  final String failure;

  /// Address of the robot on the Wi-Fi (when [step] is connected).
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
