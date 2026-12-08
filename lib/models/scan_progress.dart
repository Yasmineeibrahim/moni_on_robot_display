/// What the robot says about the scan it is running (from `/state`).
class ScanProgress {
  /// Modes in which the robot is scanning.
  static const List<String> activeModes = ['exploring', 'area', 'paused'];

  final String mode;
  final String message;

  /// Why the robot is not healthy (only when `health.ok` is false).
  final String healthWhy;

  final double? coverage;
  final String phase;
  final String quality;
  final int? frames;

  const ScanProgress({
    this.mode = '',
    this.message = '',
    this.healthWhy = '',
    this.coverage,
    this.phase = '',
    this.quality = '',
    this.frames,
  });

  bool get isActive => activeModes.contains(mode);

  /// Coverage as a text like "42%". The robot reports 0..1.
  String get coverageText {
    final double? value = coverage;
    if (value == null) return '-';
    return '${(value <= 1 ? value * 100 : value).round()}%';
  }

  /// Why the scan did not start, for the user.
  String get failureText {
    final List<String> parts = [
      if (message.isNotEmpty) message,
      if (healthWhy.isNotEmpty) healthWhy,
    ];
    return parts.isEmpty
        ? 'The robot did not start scanning.'
        : parts.join('\n');
  }

  factory ScanProgress.fromState(Map<String, dynamic> state) {
    Map<String, dynamic> section(Object? value) =>
        value is Map<String, dynamic> ? value : const {};

    final Map<String, dynamic> nav = section(state['nav']);
    final Map<String, dynamic> health = section(state['health']);
    final Map<String, dynamic> area = section(state['area']);
    final Map<String, dynamic> scan3d = section(state['scan3d']);
    final Map<String, dynamic> navHealth = section(nav['health']);

    String text(Object? value) => value == null ? '' : '$value';

    final bool healthy = health['ok'] != false;
    final String why = text(navHealth['why']).isNotEmpty
        ? text(navHealth['why'])
        : text(health['why']);

    final Object? coverage = area['coverage'];
    final Object? frames = scan3d['frames'];

    return ScanProgress(
      mode: text(nav['mode']),
      message: text(nav['msg']),
      healthWhy: healthy ? '' : why,
      coverage: coverage is num ? coverage.toDouble() : null,
      phase: text(area['phase']),
      quality: text(area['quality']),
      frames: frames is num ? frames.round() : null,
    );
  }
}
