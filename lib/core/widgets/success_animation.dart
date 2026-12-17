import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SuccessTickAnimation extends StatefulWidget {
  const SuccessTickAnimation({
    super.key,
    this.width = 247.7544403076172,
    this.height = 256.53253173828125,
    this.duration = const Duration(milliseconds: 300),
    this.autoPlay = true,
    this.assetPath = 'assets/vectors/',
    this.onComplete,
  });

  final double width;
  final double height;
  final Duration duration;
  final bool autoPlay;
  final String assetPath;
  final VoidCallback? onComplete;

  @override
  State<SuccessTickAnimation> createState() => SuccessTickAnimationState();
}

class SuccessTickAnimationState extends State<SuccessTickAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const double _designWidth = 247.7544403076172;
  static const double _designHeight = 256.53253173828125;
  static const double _frameOffsetX = 48.62;
  static const double _frameOffsetY = 176.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete?.call();
        }
      });

    if (widget.autoPlay) {
      _controller.forward();
    }
  }

  void playOnce() {
    _controller
      ..stop()
      ..value = 0.0
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double targetW = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : widget.width;
          final double targetH = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : widget.height;
          final double sx = targetW / _designWidth;
          final double sy = targetH / _designHeight;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              _buildGlow(sx, sy),
              ..._buildInwardWaveElements(sx, sy),
              _buildTickCircle(sx, sy),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGlow(double sx, double sy) {
    final Animation<double> glowOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
    );

    return Positioned(
      left: (105.43 - _frameOffsetX) * sx,
      top: (247.9 - _frameOffsetY) * sy,
      width: 128.12370301096985 * sx,
      height: 124.51203919238384 * sy,
      child: FadeTransition(
        opacity: glowOpacity,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0x3300FF55),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildTickCircle(double sx, double sy) {
    return Positioned(
      left: (121.59 - _frameOffsetX) * sx,
      top: (261.75 - _frameOffsetY) * sy,
      width: 95.80421448355108 * sx,
      height: 94.98496246933954 * sy,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF00CD66),
          shape: BoxShape.circle,
        ),
        child: Stack(
          children: [
            Positioned(
              left: (149.29 - 121.59) * sx,
              top: (297.53 - 261.75) * sy,
              width: 40.39936828613281 * sx,
              height: 23.08535385131836 * sy,
              child: CustomPaint(
                painter: _TickPainter(strokeWidth: 4.0 * ((sx + sy) / 2)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildInwardWaveElements(double sx, double sy) {
    final double cx = (121.59 - _frameOffsetX + (95.80421448355108 / 2)) * sx;
    final double cy = (261.75 - _frameOffsetY + (94.98496246933954 / 2)) * sy;
    final double baseRadius = 86.0 * math.min(sx, sy);
    final String base = widget.assetPath;

    final List<_WaveSpec> specs = [
      _WaveSpec(
        angleDeg: -165,
        radius: baseRadius * 1.32,
        width: 78.0 * sx,
        height: 32.0 * sy,
        start: 0.05,
        end: 0.42,
        child: SvgPicture.asset('${base}Vector 64.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: -95,
        radius: baseRadius * 1.36,
        width: 96.0 * sx,
        height: 40.0 * sy,
        start: 0.07,
        end: 0.44,
        child: SvgPicture.asset('${base}Vector 67.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: -25,
        radius: baseRadius * 1.36,
        width: 96.0 * sx,
        height: 40.0 * sy,
        start: 0.09,
        end: 0.46,
        child: SvgPicture.asset('${base}Vector 66.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: 45,
        radius: baseRadius * 1.36,
        width: 96.0 * sx,
        height: 40.0 * sy,
        start: 0.11,
        end: 0.48,
        child: Image.asset('${base}Vector 64.png', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: 115,
        radius: baseRadius * 1.36,
        width: 96.0 * sx,
        height: 40.0 * sy,
        start: 0.13,
        end: 0.50,
        child: SvgPicture.asset('${base}Vector 65.svg', fit: BoxFit.contain),
      ),

      _WaveSpec(
        angleDeg: -130,
        radius: baseRadius * 1.06,
        width: 32.0 * sx,
        height: 35.0 * sy,
        start: 0.22,
        end: 0.58,
        child: SvgPicture.asset('${base}Vector 76.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: -60,
        radius: baseRadius * 1.06,
        width: 34.0 * sx,
        height: 38.0 * sy,
        start: 0.25,
        end: 0.61,
        child: SvgPicture.asset('${base}Vector 82.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: 10,
        radius: baseRadius * 1.06,
        width: 32.0 * sx,
        height: 35.0 * sy,
        start: 0.28,
        end: 0.64,
        child: SvgPicture.asset('${base}Vector 81.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: 80,
        radius: baseRadius * 1.06,
        width: 34.0 * sx,
        height: 38.0 * sy,
        start: 0.31,
        end: 0.67,
        child: SvgPicture.asset('${base}Vector 78.svg', fit: BoxFit.contain),
      ),
      _WaveSpec(
        angleDeg: 150,
        radius: baseRadius * 1.06,
        width: 32.0 * sx,
        height: 35.0 * sy,
        start: 0.34,
        end: 0.70,
        child: SvgPicture.asset('${base}Vector 80.svg', fit: BoxFit.contain),
      ),
    ];

    return specs.map((spec) {
      final double rad = spec.angleDeg * math.pi / 180.0;
      final double dx = math.cos(rad);
      final double dy = math.sin(rad);

      final double centerX = cx + spec.radius * dx;
      final double centerY = cy + spec.radius * dy;

      final Animation<double> progress = CurvedAnimation(
        parent: _controller,
        curve: Interval(spec.start, spec.end, curve: Curves.easeOutCubic),
      );

      return Positioned(
        left: centerX - (spec.width / 2),
        top: centerY - (spec.height / 2),
        width: spec.width,
        height: spec.height,
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, child) {
            final double p = progress.value.clamp(0.0, 1.0);
            return Opacity(
              opacity: (p * 2.0).clamp(0.0, 1.0),
              child: ClipRect(
                clipper: _InwardSweepClipper(progress: p, dirX: dx, dirY: dy),
                child: child,
              ),
            );
          },
          child: Transform.rotate(angle: rad, child: spec.child),
        ),
      );
    }).toList();
  }
}

class _WaveSpec {
  const _WaveSpec({
    required this.angleDeg,
    required this.radius,
    required this.width,
    required this.height,
    required this.start,
    required this.end,
    required this.child,
  });

  final double angleDeg;
  final double radius;
  final double width;
  final double height;
  final double start;
  final double end;
  final Widget child;
}

class _InwardSweepClipper extends CustomClipper<Rect> {
  const _InwardSweepClipper({
    required this.progress,
    required this.dirX,
    required this.dirY,
  });

  final double progress;
  final double dirX;
  final double dirY;

  @override
  Rect getClip(Size size) {
    final double t = progress.clamp(0.0, 1.0);

    double left = 0;
    double right = size.width;
    if (dirX.abs() >= 0.25) {
      if (dirX >= 0) {
        left = size.width * (1.0 - t);
      } else {
        right = size.width * t;
      }
    }

    double top = 0;
    double bottom = size.height;
    if (dirY.abs() >= 0.25) {
      if (dirY >= 0) {
        top = size.height * (1.0 - t);
      } else {
        bottom = size.height * t;
      }
    }

    return Rect.fromLTRB(left, top, right, bottom);
  }

  @override
  bool shouldReclip(covariant _InwardSweepClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.dirX != dirX ||
      oldClipper.dirY != dirY;
}

class _TickPainter extends CustomPainter {
  const _TickPainter({required this.strokeWidth});

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path path = Path()
      ..moveTo(0, size.height * 0.52)
      ..lineTo(size.width * 0.36, size.height)
      ..lineTo(size.width, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TickPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth;
}
