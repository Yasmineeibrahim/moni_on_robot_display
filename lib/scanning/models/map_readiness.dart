/// Whether the robot knows which map it is on, so that it can scan.
enum MapReadiness {
  ready,

  /// The robot thinks it knows the place and waits for someone to confirm it
  /// on its own page.
  needsAnswer,

  /// The robot did not answer, or did not get a map ready in time.
  unreachable;

  /// What to tell the user when not [ready].
  String get failureText => this == needsAnswer
      ? 'The robot asks "Where am I?". Answer on the robot\'s page, then try again.'
      : 'Could not reach the robot. Is the iPad on the same Wi-Fi?';
}
