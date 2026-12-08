sealed class ConnectEvent {
  const ConnectEvent();
}

/// The user typed or deleted a digit of the robot ID.
class ConnectIdChanged extends ConnectEvent {
  final String id;

  const ConnectIdChanged(this.id);
}

/// The user pressed the "Connect" button.
class ConnectSubmitted extends ConnectEvent {
  const ConnectSubmitted();
}

/// The user chose to set up the robot's Wi-Fi over Bluetooth directly
/// (e.g. to move the robot to another network).
class ConnectBluetoothRequested extends ConnectEvent {
  const ConnectBluetoothRequested();
}
