import 'dart:math' as math;
import 'dart:ui';

class PlanWall {
  final Offset a;
  final Offset b;
  final bool pillar;

  const PlanWall(this.a, this.b, this.pillar);

  double get length => (b - a).distance;
}

class PlanOpening {
  final Offset a;
  final Offset b;
  final bool door;

  const PlanOpening(this.a, this.b, this.door);
}

class FloorPlan {
  final List<PlanWall> walls;
  final List<PlanOpening> openings;
  final List<Offset> outline;
  final List<List<Offset>> furniture;
  final double areaM2;
  final Rect bounds;

  const FloorPlan({
    required this.walls,
    required this.openings,
    required this.outline,
    required this.furniture,
    required this.areaM2,
    required this.bounds,
  });

  double get wallLengthM => walls.fold(0.0, (sum, w) => sum + w.length);

  static FloorPlan? fromJson(Object? json) {
    if (json is! Map) return null;
    Offset? point(Object? raw) {
      if (raw is! List || raw.length < 2) return null;
      final Object? x = raw[0];
      final Object? y = raw[1];
      return x is num && y is num ? Offset(x.toDouble(), y.toDouble()) : null;
    }

    List<Offset> points(Object? raw) {
      if (raw is! List) return const [];
      return [
        for (final Object? p in raw)
          if (point(p) != null) point(p)!,
      ];
    }

    final List<PlanWall> walls = [];
    final Object? rawWalls = json['walls'];
    if (rawWalls is List) {
      for (final Object? w in rawWalls) {
        if (w is! Map) continue;
        final Offset? a = point(w['a']);
        final Offset? b = point(w['b']);
        if (a != null && b != null) walls.add(PlanWall(a, b, w['pillar'] == true));
      }
    }

    final List<PlanOpening> openings = [];
    final Object? rawOpenings = json['openings'];
    if (rawOpenings is List) {
      for (final Object? o in rawOpenings) {
        if (o is! Map) continue;
        final Offset? a = point(o['a']);
        final Offset? b = point(o['b']);
        if (a != null && b != null) {
          openings.add(PlanOpening(a, b, o['door'] == true));
        }
      }
    }

    final List<Offset> outline = points(json['outline']);
    final List<List<Offset>> furniture = [];
    final Object? rawFurniture = json['furniture'];
    if (rawFurniture is List) {
      for (final Object? f in rawFurniture) {
        final List<Offset> poly = points(f);
        if (poly.length >= 3) furniture.add(poly);
      }
    }

    final List<Offset> all = [
      ...outline,
      for (final PlanWall w in walls) ...[w.a, w.b],
    ];
    if (all.isEmpty) return null;
    double minX = all.first.dx, maxX = all.first.dx;
    double minY = all.first.dy, maxY = all.first.dy;
    for (final Offset p in all) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    final Object? area = json['area_m2'];
    return FloorPlan(
      walls: walls,
      openings: openings,
      outline: outline,
      furniture: furniture,
      areaM2: area is num ? area.toDouble() : 0,
      bounds: Rect.fromLTRB(minX, minY, maxX, maxY),
    );
  }
}
