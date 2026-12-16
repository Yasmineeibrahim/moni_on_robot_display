import 'dart:ui';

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

  /// Name of the 3D scan being recorded (null when not recording).
  final String? session;

  /// Area mapped so far in square metres, and 3D points collected.
  final double? areaM2;
  final int? points;

  /// Robot position on the map in metres, and its heading in radians.
  final Offset? pose;
  final double yaw;

  const ScanProgress({
    this.mode = '',
    this.message = '',
    this.healthWhy = '',
    this.coverage,
    this.phase = '',
    this.quality = '',
    this.frames,
    this.session,
    this.areaM2,
    this.points,
    this.pose,
    this.yaw = 0,
  });

  /// Mapping progress 0..1 (from the coverage, which is a percentage).
  double get progress => ((coverage ?? 0) / 100).clamp(0.0, 1.0);

  bool get isActive => activeModes.contains(mode);

  /// Coverage as a text like "42%". The robot reports 0..1.
  String get coverageText {
    final double? value = coverage;
    if (value == null) return '-';
    return '${value.round()}%';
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
    final Map<String, dynamic> area = section(nav['area']);
    final Map<String, dynamic> scan3d = section(nav['scan3d']);
    final Map<String, dynamic> navHealth = section(nav['health']);

    String text(Object? value) => value == null ? '' : '$value';

    final bool healthy = health['ok'] != false;
    final String why = text(navHealth['why']).isNotEmpty
        ? text(navHealth['why'])
        : text(health['why']);

    final Object? coverage = area['coverage'];
    final Object? frames = scan3d['frames'];
    final Object? areaM2 = area['m2'] ?? area['area'] ?? area['area_m2'];
    final Object? points = scan3d['points'];

    Offset? pose;
    double yaw = 0;
    final Object? rawPose = nav['pose'];
    if (rawPose is Map && rawPose['x'] is num && rawPose['y'] is num) {
      pose = Offset(
        (rawPose['x'] as num).toDouble(),
        (rawPose['y'] as num).toDouble(),
      );
      final Object? heading = rawPose['yaw'] ?? rawPose['th'];
      if (heading is num) yaw = heading.toDouble();
    } else if (rawPose is List &&
        rawPose.length >= 2 &&
        rawPose[0] is num &&
        rawPose[1] is num) {
      pose = Offset(
        (rawPose[0] as num).toDouble(),
        (rawPose[1] as num).toDouble(),
      );
      if (rawPose.length > 2 && rawPose[2] is num) {
        yaw = (rawPose[2] as num).toDouble();
      }
    }

    return ScanProgress(
      mode: text(nav['mode']),
      message: text(nav['msg']),
      healthWhy: healthy ? '' : why,
      coverage: coverage is num ? coverage.toDouble() : null,
      phase: text(area['phase']),
      quality: text(area['quality']),
      frames: frames is num ? frames.round() : null,
      session: scan3d['session'] is String ? scan3d['session'] as String : null,
      areaM2: areaM2 is num ? areaM2.toDouble() : null,
      points: points is num ? points.round() : null,
      pose: pose,
      yaw: yaw,
    );
  }
}
