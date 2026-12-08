import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A small 3D floor plan that slowly turns around. Walls are drawn as real
/// boxes and sorted by depth, so the view changes as it rotates. Highlights
/// show either two chosen rooms or the whole floor and fade between them.
class FloorPlan3D extends StatefulWidget {
  /// true highlights the whole floor, false highlights the two rooms.
  final bool wholeArea;

  const FloorPlan3D({super.key, required this.wholeArea});

  @override
  State<FloorPlan3D> createState() => _FloorPlan3DState();
}

class _FloorPlan3DState extends State<FloorPlan3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.wholeArea ? 1 : 0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        builder: (context, whole, _) => AnimatedBuilder(
          animation: spin,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _FloorPainter(spin.value, whole),
          ),
        ),
      ),
    );
  }
}

class _Box {
  final double x1, y1, x2, y2, height;

  const _Box(this.x1, this.y1, this.x2, this.y2, this.height);
}

class _FloorPainter extends CustomPainter {
  final double t; // 0..1 turn
  final double whole; // 0 = two rooms, 1 = whole floor

  _FloorPainter(this.t, this.whole);

  static const double width = 420;
  static const double depth = 300;
  static const double wallHeight = 52;
  static const double wallThick = 8;

  // elevation of the camera
  static const double sinTilt = 0.62;
  static final double cosTilt = sqrt(1 - sinTilt * sinTilt);

  static List<_Box> _walls() {
    final List<_Box> w = [];
    void h(double x1, double x2, double y) =>
        w.add(_Box(x1, y - wallThick / 2, x2, y + wallThick / 2, wallHeight));
    void v(double y1, double y2, double x) =>
        w.add(_Box(x - wallThick / 2, y1, x + wallThick / 2, y2, wallHeight));

    // outer walls
    h(0, width, 0);
    h(0, width, depth);
    v(0, depth, 0);
    v(0, depth, width);
    // top row of small rooms
    v(0, 110, 110);
    v(0, 110, 200);
    v(0, 110, 300);
    h(0, 90, 110);
    h(125, 200, 110);
    h(200, 330, 110);
    h(360, width, 110);
    // left lower room
    h(0, 170, 160);
    v(160, 205, 170);
    v(245, depth, 170);
    // right lower room
    h(210, 270, 130);
    h(320, width, 130);
    v(130, 195, 210);
    v(235, depth, 210);
    // middle divider
    v(110, 160, 110);
    return w;
  }

  static final List<_Box> walls = _walls();

  // the two rooms that are highlighted, as x1,y1,x2,y2
  static const List<Rect> rooms = [
    Rect.fromLTRB(8, 168, 164, 292),
    Rect.fromLTRB(216, 136, 412, 292),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double angle = 2 * pi * t;
    final double ca = cos(angle), sa = sin(angle);
    const double cx = width / 2, cy = depth / 2;
    final double scale = min(
      size.width / 540,
      (size.height - 20) / (2 * 235 * sinTilt + wallHeight),
    );
    final Offset origin = Offset(size.width / 2, size.height / 2 + 14);

    // rotate a model point about the centre, returns (x', depth y')
    Offset rot(double x, double y) {
      final double dx = x - cx, dy = y - cy;
      return Offset(dx * ca - dy * sa, dx * sa + dy * ca);
    }

    Offset project(double x, double y, double z) {
      final Offset r = rot(x, y);
      return Offset(
        origin.dx + r.dx * scale,
        origin.dy + (r.dy * sinTilt - z * cosTilt) * scale,
      );
    }

    Path quad(List<Offset> p) => Path()..addPolygon(p, true);

    // soft shadow on the ground
    canvas.drawOval(
      Rect.fromCenter(
        center: origin.translate(0, 34 * scale),
        width: 560 * scale,
        height: 300 * scale,
      ),
      Paint()
        ..color = AppColors.black.withValues(alpha: 0.10)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 26 * scale),
    );

    // floor slab: sides then top
    const double slab = 10;
    final List<Offset> c = [
      const Offset(0, 0),
      const Offset(width, 0),
      const Offset(width, depth),
      const Offset(0, depth),
    ];
    for (int i = 0; i < 4; i++) {
      final Offset a = c[i], b = c[(i + 1) % 4];
      if (_normalY(a, b, ca, sa) <= 0) continue;
      canvas.drawPath(
        quad([
          project(a.dx, a.dy, 0),
          project(b.dx, b.dy, 0),
          project(b.dx, b.dy, -slab),
          project(a.dx, a.dy, -slab),
        ]),
        Paint()..color = const Color(0xFFD5D5DA),
      );
    }
    canvas.drawPath(
      quad([for (final o in c) project(o.dx, o.dy, 0)]),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7F7F9), Color(0xFFE6E6EA)],
        ).createShader(Offset.zero & size),
    );

    // highlighted floor areas
    final double pulse = 0.5 + 0.5 * sin(2 * pi * t * 24 / 3);
    void highlight(Rect r, double strength) {
      if (strength <= 0.01) return;
      final Path p = quad([
        project(r.left, r.top, 0.3),
        project(r.right, r.top, 0.3),
        project(r.right, r.bottom, 0.3),
        project(r.left, r.bottom, 0.3),
      ]);
      canvas.drawPath(
        p,
        Paint()
          ..color =
              AppColors.red.withValues(alpha: (0.25 + 0.12 * pulse) * strength),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = AppColors.red.withValues(alpha: strength)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final Rect r in rooms) {
      highlight(r, 1 - whole);
    }
    highlight(const Rect.fromLTRB(4, 4, width - 4, depth - 4), whole);

    // walls, far to near
    final List<_Box> sorted = [...walls]..sort((a, b) {
        final double da = rot((a.x1 + a.x2) / 2, (a.y1 + a.y2) / 2).dy;
        final double db = rot((b.x1 + b.x2) / 2, (b.y1 + b.y2) / 2).dy;
        return da.compareTo(db);
      });

    for (final _Box b in sorted) {
      final List<Offset> base = [
        Offset(b.x1, b.y1),
        Offset(b.x2, b.y1),
        Offset(b.x2, b.y2),
        Offset(b.x1, b.y2),
      ];
      for (int i = 0; i < 4; i++) {
        final Offset a = base[i], d = base[(i + 1) % 4];
        final double ny = _normalY(a, d, ca, sa);
        if (ny <= 0) continue; // faces away from the camera
        final double nx = _normalX(a, d, ca, sa);
        // light comes from the upper left
        final double shade = (0.5 - 0.5 * nx).clamp(0.0, 1.0);
        final Color color = Color.lerp(
          const Color(0xFFF4F4F6),
          const Color(0xFFC9C9D0),
          shade,
        )!;
        canvas.drawPath(
          quad([
            project(a.dx, a.dy, 0),
            project(d.dx, d.dy, 0),
            project(d.dx, d.dy, b.height),
            project(a.dx, a.dy, b.height),
          ]),
          Paint()..color = color,
        );
      }
      // wall top
      canvas.drawPath(
        quad([for (final o in base) project(o.dx, o.dy, b.height)]),
        Paint()..color = const Color(0xFFFFFFFF),
      );
      canvas.drawPath(
        quad([for (final o in base) project(o.dx, o.dy, b.height)]),
        Paint()
          ..color = const Color(0xFFBDBDC4).withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    // red glow rising from the highlighted outlines (drawn over the walls)
    void curtain(Rect r, double strength) {
      if (strength <= 0.01) return;
      final List<Offset> o = [
        Offset(r.left, r.top),
        Offset(r.right, r.top),
        Offset(r.right, r.bottom),
        Offset(r.left, r.bottom),
      ];
      for (int i = 0; i < 4; i++) {
        final Offset a = o[i], d = o[(i + 1) % 4];
        final Offset p0 = project(a.dx, a.dy, 0);
        final Offset p1 = project(d.dx, d.dy, 0);
        final Offset p2 = project(d.dx, d.dy, 26);
        final Offset p3 = project(a.dx, a.dy, 26);
        canvas.drawPath(
          quad([p0, p1, p2, p3]),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                AppColors.red.withValues(alpha: 0.28 * strength),
                AppColors.red.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromPoints(p0, p3)
                .expandToInclude(Rect.fromPoints(p1, p2))),
        );
      }
    }

    for (final Rect r in rooms) {
      curtain(r, 1 - whole);
    }
    curtain(const Rect.fromLTRB(4, 4, width - 4, depth - 4), whole);
  }

  // outward normal of edge a->b (model polygon wound clockwise on screen),
  // rotated into view space
  static double _normalY(Offset a, Offset b, double ca, double sa) {
    final double ex = b.dx - a.dx, ey = b.dy - a.dy;
    // outward normal for this winding is (ey, -ex)
    final double nx = ey, ny = -ex;
    return nx * sa + ny * ca;
  }

  static double _normalX(Offset a, Offset b, double ca, double sa) {
    final double ex = b.dx - a.dx, ey = b.dy - a.dy;
    final double nx = ey, ny = -ex;
    final double len = sqrt(nx * nx + ny * ny);
    return (nx * ca - ny * sa) / len;
  }

  @override
  bool shouldRepaint(_FloorPainter old) => old.t != t || old.whole != whole;
}
