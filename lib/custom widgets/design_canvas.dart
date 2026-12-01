import 'package:flutter/material.dart';

/// Lays [child] out on a fixed design canvas (e.g. 834 x 1194) and scales it
/// to fit the screen. An optional [backdrop] is placed at [backdropTop]
/// (in design units) but stretched over the full screen width, so it never
/// shows an edge at the sides.
class DesignCanvas extends StatelessWidget {
  final double width;
  final double height;
  final Widget child;
  final Widget? backdrop;
  final double backdropTop;

  const DesignCanvas({
    super.key,
    required this.child,
    this.width = 834,
    this.height = 1194,
    this.backdrop,
    this.backdropTop = 0,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pad = MediaQuery.paddingOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availW = constraints.maxWidth;
        final double availH = constraints.maxHeight - pad.top - pad.bottom;
        final double scale = (availW / width) < (availH / height)
            ? availW / width
            : availH / height;
        final double canvasTop = pad.top + (availH - height * scale) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            if (backdrop != null)
              Positioned(
                left: 0,
                right: 0,
                top: canvasTop + backdropTop * scale,
                child: backdrop!,
              ),
            Padding(
              padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(width: width, height: height, child: child),
              ),
            ),
          ],
        );
      },
    );
  }
}
