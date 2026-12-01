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
