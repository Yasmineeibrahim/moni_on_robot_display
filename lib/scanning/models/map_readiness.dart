enum MapReadiness {
  ready,

  needsAnswer,

  unreachable;

  String get failureText => this == needsAnswer
      ? 'The robot asks "Where am I?". Answer on the robot\'s page, then try again.'
      : 'Could not reach the robot. Is the iPad on the same Wi-Fi?';
}
