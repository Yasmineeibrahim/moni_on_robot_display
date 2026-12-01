enum WifiStatus { editing, submitted }

class WifiState {
  final String ssid;
  final String password;
  final WifiStatus status;

  const WifiState({
    this.ssid = '',
    this.password = '',
    this.status = WifiStatus.editing,
  });

  /// The password may be empty for open networks.
  bool get canSubmit => ssid.trim().isNotEmpty;

  WifiState copyWith({String? ssid, String? password, WifiStatus? status}) =>
      WifiState(
        ssid: ssid ?? this.ssid,
        password: password ?? this.password,
        status: status ?? this.status,
      );
}
