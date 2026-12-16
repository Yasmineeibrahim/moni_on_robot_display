sealed class ConnectEvent {
  const ConnectEvent();
}

class ConnectIdChanged extends ConnectEvent {
  final String id;

  const ConnectIdChanged(this.id);
}

class ConnectSubmitted extends ConnectEvent {
  const ConnectSubmitted();
}

class ConnectBluetoothRequested extends ConnectEvent {
  const ConnectBluetoothRequested();
}
