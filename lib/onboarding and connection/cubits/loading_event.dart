sealed class LoadingEvent {
  const LoadingEvent();
}

/// The loading screen opened and the connection should begin.
class LoadingStarted extends LoadingEvent {
  const LoadingStarted();
}
