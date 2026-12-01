sealed class WifiEvent {
  const WifiEvent();
}

class WifiNameChanged extends WifiEvent {
  final String ssid;

  const WifiNameChanged(this.ssid);
}

class WifiPasswordChanged extends WifiEvent {
  final String password;

  const WifiPasswordChanged(this.password);
}

/// The user pressed "Send to robot".
class WifiSubmitted extends WifiEvent {
  const WifiSubmitted();
}
