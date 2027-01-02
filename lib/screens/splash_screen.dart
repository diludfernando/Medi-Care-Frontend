import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medi_care_frontend/screens/home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.animationDuration = const Duration(milliseconds: 2450),
    this.holdDuration = const Duration(milliseconds: 550),
  });

  final Duration animationDuration;
  final Duration holdDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _brandName = 'MEDICARE';

  late final AnimationController _controller;

  late final Animation<double> _heartDraw;
  late final Animation<double> _heartFill;
  late final Animation<double> _dotPop;
  late final Animation<double> _badgeScale;
  late final Animation<double> _plusReveal;
  late final Animation<double> _heartbeat;
  late final Animation<double> _ripple1;
  late final Animation<double> _ripple2;
  late final Animation<double> _shimmerProgress;
  late final List<Animation<double>> _letterAnimations;

  Timer? _holdTimer;
  bool _firstBeatHapticFired = false;
  bool _secondBeatHapticFired = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    // Stage 1: Heart outline draws itself smoothly
    _heartDraw = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.38, curve: Curves.easeInOutCubic),
    );

    // Stage 2: Soft periwinkle fill blooms in + signature upper-left dot pops
    _heartFill = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.48, curve: Curves.easeOut),
    );
    _dotPop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.50, curve: Curves.easeOutBack),
    );

    // Stage 3: Circular medical-plus badge springs into bottom-right
    _badgeScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.62, curve: Curves.easeOutBack),
    );
    _plusReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.46, 0.68, curve: Curves.easeOutBack),
    );

    // Stage 4: Subtle double-pulse heartbeat + radiating ripple rings
    _heartbeat = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 58),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.07).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 7,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.07, end: 0.99).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 7,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.99, end: 1.035).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 7,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.035, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 21,
      ),
    ]).animate(_controller);

    _ripple1 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 0.92, curve: Curves.easeOutCubic),
    );
    _ripple2 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOutCubic),
    );

    // Stage 5: Kinetic letter-by-letter cascade for "MEDICARE"
    _letterAnimations = List<Animation<double>>.generate(
      _brandName.length,
      (index) {
        final start = 0.50 + (index * 0.024);
        final end = (start + 0.16).clamp(0.0, 0.92);
        return CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        );
      },
    );

    // Stage 6: Soft diagonal light shimmer sweep across the title once settled
    _shimmerProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.76, 0.98, curve: Curves.easeInOut),
    );

    // Subtle haptic feedback timed to the double heartbeat pulse
    _controller.addListener(_handleHapticPulse);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _holdTimer = Timer(widget.holdDuration, _navigateToHome);
      }
    });

    _controller.forward();
  }

  void _handleHapticPulse() {
    final v = _controller.value;
    if (!_firstBeatHapticFired && v >= 0.59) {
      _firstBeatHapticFired = true;
      HapticFeedback.lightImpact();
    } else if (!_secondBeatHapticFired && v >= 0.72) {
      _secondBeatHapticFired = true;
      HapticFeedback.lightImpact();
    }
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, _, _) => const HomePage(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          final slideIn = Tween<Offset>(
            begin: const Offset(0, 0.045),
            end: Offset.zero,
          ).animate(curved);
          final scaleIn = Tween<double>(begin: 0.98, end: 1.0).animate(curved);

          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: slideIn,
              child: ScaleTransition(
                scale: scaleIn,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _controller.removeListener(_handleHapticPulse);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: Center(
        child: Semantics(
          label: 'Medi-Care animated logo',
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 240,
                    height: 196,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Soft expanding heartbeat ripple rings behind the logo
                        _HeartbeatRippleRing(progress: _ripple1.value),
                        _HeartbeatRippleRing(
                          progress: _ripple2.value,
                          maxRadius: 108,
                        ),
                        Transform.scale(
                          scale: _heartbeat.value,
                          child: SizedBox(
                            width: 176,
                            height: 158,
                            child: CustomPaint(
                              painter: _MediCareLogoPainter(
                                heartDrawProgress: _heartDraw.value,
                                heartFillOpacity: _heartFill.value,
                                dotScale: _dotPop.value.clamp(0.0, 1.3),
                                badgeScale: _badgeScale.value.clamp(0.0, 1.3),
                                plusScale: _plusReveal.value.clamp(0.0, 1.3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Kinetic letter-by-letter "MEDICARE" with diagonal light shimmer
                  Semantics(
                    label: _brandName,
                    excludeSemantics: true,
                    child: _ShimmerSweep(
                      progress: _shimmerProgress.value,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List<Widget>.generate(_brandName.length, (i) {
                          final t = _letterAnimations[i].value;
                          return Transform.translate(
                            offset: Offset(0, (1.0 - t) * 16),
                            child: Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: Text(
                                _brandName[i],
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.8,
                                  color: Color(0xFF1E3A8A),
                                  height: 1.1,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeartbeatRippleRing extends StatelessWidget {
  const _HeartbeatRippleRing({
    required this.progress,
    this.maxRadius = 118,
  });

  final double progress;
  final double maxRadius;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return const SizedBox.shrink();

    final size = (58 + (maxRadius * 2 - 58) * progress);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFE3ECFF).withValues(alpha: 0.36 * opacity),
          border: Border.all(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.16 * opacity),
            width: 1.8,
          ),
        ),
      ),
    );
  }
}

class _ShimmerSweep extends StatelessWidget {
  const _ShimmerSweep({
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return child;

    final sweep = -0.6 + (progress * 2.2);
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment(sweep - 0.35, -0.4),
          end: Alignment(sweep + 0.35, 0.4),
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.55),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}

class _MediCareLogoPainter extends CustomPainter {
  const _MediCareLogoPainter({
    required this.heartDrawProgress,
    required this.heartFillOpacity,
    required this.dotScale,
    required this.badgeScale,
    required this.plusScale,
  });

  final double heartDrawProgress;
  final double heartFillOpacity;
  final double dotScale;
  final double badgeScale;
  final double plusScale;

  static const Color _navy = Color(0xFF1E3A8A);
  static const Color _softBlueFill = Color(0xFFE3ECFF);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fullHeartPath = _buildFullHeartPath(w, h);

    // Soft periwinkle fill inside the heart
    if (heartFillOpacity > 0) {
      final fillPaint = Paint()
        ..color = _softBlueFill.withValues(alpha: heartFillOpacity)
        ..style = PaintingStyle.fill;
      canvas.drawPath(fullHeartPath, fillPaint);
    }

    // Main broken-stroke heart outline (leaves gap at upper-left for the accent dot)
    if (heartDrawProgress > 0) {
      final strokePaint = Paint()
        ..color = _navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.058
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final metrics = fullHeartPath.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final totalLen = metric.length;
        final visibleStart = totalLen * 0.05;
        final visibleEnd = totalLen * 0.915;
        final drawEnd =
            visibleStart + (visibleEnd - visibleStart) * heartDrawProgress;
        final partial = metric.extractPath(visibleStart, drawEnd);
        canvas.drawPath(partial, strokePaint);
      }
    }

    // Signature accent dot in the upper-left break of the heart
    if (dotScale > 0) {
      final dotCenter = Offset(w * 0.135, h * 0.255);
      final dotRadius = w * 0.031 * dotScale;
      canvas.drawCircle(dotCenter, dotRadius, Paint()..color = _navy);
    }

    // Overlapping circular medical-plus badge in bottom-right
    if (badgeScale > 0) {
      final badgeCenter = Offset(w * 0.695, h * 0.645);
      final badgeRadius = w * 0.228;

      canvas.save();
      canvas.translate(badgeCenter.dx, badgeCenter.dy);
      canvas.scale(badgeScale);

      // White circle backdrop
      canvas.drawCircle(
        Offset.zero,
        badgeRadius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );

      // Thick Deep Navy outer ring
      canvas.drawCircle(
        Offset.zero,
        badgeRadius,
        Paint()
          ..color = _navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.056,
      );

      // Medical cross (plus) inside the circle
      if (plusScale > 0) {
        canvas.save();
        final angle = (1.0 - plusScale.clamp(0.0, 1.0)) * (-math.pi / 4);
        canvas.rotate(angle);
        canvas.scale(plusScale);

        final plusPath = _buildRoundedPlusPath(badgeRadius * 0.56);

        canvas.drawPath(
          plusPath,
          Paint()
            ..color = _softBlueFill
            ..style = PaintingStyle.fill,
        );

        canvas.drawPath(
          plusPath,
          Paint()
            ..color = _navy
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.044
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );

        canvas.restore();
      }

      canvas.restore();
    }
  }

  Path _buildFullHeartPath(double w, double h) {
    final path = Path();

    path.moveTo(w * 0.175, h * 0.175);

    path.cubicTo(
      w * 0.255,
      h * 0.055,
      w * 0.415,
      h * 0.075,
      w * 0.470,
      h * 0.175,
    );

    path.cubicTo(
      w * 0.535,
      h * 0.065,
      w * 0.720,
      h * 0.055,
      w * 0.790,
      h * 0.195,
    );

    path.cubicTo(
      w * 0.855,
      h * 0.330,
      w * 0.765,
      h * 0.555,
      w * 0.485,
      h * 0.775,
    );

    path.cubicTo(
      w * 0.455,
      h * 0.800,
      w * 0.435,
      h * 0.800,
      w * 0.405,
      h * 0.775,
    );

    path.cubicTo(
      w * 0.180,
      h * 0.585,
      w * 0.095,
      h * 0.425,
      w * 0.125,
      h * 0.310,
    );

    path.cubicTo(
      w * 0.135,
      h * 0.255,
      w * 0.150,
      h * 0.210,
      w * 0.175,
      h * 0.175,
    );

    path.close();
    return path;
  }

  Path _buildRoundedPlusPath(double armLength) {
    final halfArm = armLength * 0.36;
    final r = armLength * 0.16;

    final hBar = RRect.fromLTRBR(
      -armLength,
      -halfArm,
      armLength,
      halfArm,
      Radius.circular(r),
    );
    final vBar = RRect.fromLTRBR(
      -halfArm,
      -armLength,
      halfArm,
      armLength,
      Radius.circular(r),
    );

    final hPath = Path()..addRRect(hBar);
    final vPath = Path()..addRRect(vBar);
    return Path.combine(PathOperation.union, hPath, vPath);
  }

  @override
  bool shouldRepaint(covariant _MediCareLogoPainter oldDelegate) {
    return oldDelegate.heartDrawProgress != heartDrawProgress ||
        oldDelegate.heartFillOpacity != heartFillOpacity ||
        oldDelegate.dotScale != dotScale ||
        oldDelegate.badgeScale != badgeScale ||
        oldDelegate.plusScale != plusScale;
  }
}
