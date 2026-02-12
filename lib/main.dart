import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ValentineApp());

enum EmojiType { sweet, party }

class ValentineApp extends StatelessWidget {
  const ValentineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const ValentineHome(),
    );
  }
}

class ValentineHome extends StatefulWidget {
  const ValentineHome({super.key});

  @override
  State<ValentineHome> createState() => _ValentineHomeState();
}

class _ValentineHomeState extends State<ValentineHome>
    with SingleTickerProviderStateMixin {
  EmojiType selected = EmojiType.sweet;

  final List<Offset> points = [];

  late final AnimationController pulseCtrl;
  late final Animation<double> pulse;

  bool showBalloons = false;
  final Random rng = Random(7);
  final List<_Balloon> balloons = [];

  @override
  void initState() {
    super.initState();

    pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    pulse = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: pulseCtrl, curve: Curves.easeInOut),
    );

    pulseCtrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) pulseCtrl.reverse();
      if (s == AnimationStatus.dismissed && pulseCtrl.isAnimating) {
        pulseCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    pulseCtrl.dispose();
    super.dispose();
  }

  void togglePulse() {
    if (pulseCtrl.isAnimating) {
      pulseCtrl.stop();
      setState(() {});
    } else {
      pulseCtrl.forward();
      setState(() {});
    }
  }

  void dropBalloons() {
    balloons.clear();
    for (int i = 0; i < 14; i++) {
      balloons.add(_Balloon(
        x: rng.nextDouble(),
        y: 1.2 + rng.nextDouble() * 0.6,
        speed: 0.002 + rng.nextDouble() * 0.003,
        wobbleSeed: rng.nextDouble() * 1000,
      ));
    }
    setState(() => showBalloons = true);
  }

  @override
  Widget build(BuildContext context) {
    final isPulsing = pulseCtrl.isAnimating;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cupid's Canvas"),
        actions: [
          IconButton(
            tooltip: 'Clear drawing',
            onPressed: () => setState(points.clear),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          // ✅ Asset proof (document requirement)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/love_icon.png',
                  width: 42,
                  height: 42,
                  // IMPORTANT: show the REAL error if it fails
                  errorBuilder: (context, error, stackTrace) {
                    return Text(
                      '❌ Asset load failed:\n$error',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    );
                  },
                ),
                const SizedBox(width: 10),
                const Text(
                  'Assets Loaded ✅',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<EmojiType>(
                  value: selected,
                  items: const [
                    DropdownMenuItem(
                      value: EmojiType.sweet,
                      child: Text('Sweet Heart'),
                    ),
                    DropdownMenuItem(
                      value: EmojiType.party,
                      child: Text('Party Heart'),
                    ),
                  ],
                  onChanged: (v) => setState(() => selected = v ?? selected),
                ),
                FilledButton.icon(
                  onPressed: togglePulse,
                  icon: Icon(isPulsing ? Icons.pause : Icons.favorite),
                  label: Text(isPulsing ? 'Stop Pulse' : 'Pulse'),
                ),
                FilledButton.tonalIcon(
                  onPressed: dropBalloons,
                  icon: const Icon(Icons.celebration),
                  label: const Text('Drop Balloons'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => setState(() => showBalloons = false),
                  icon: const Icon(Icons.visibility_off),
                  label: const Text('Hide Balloons'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasSize =
                    Size(constraints.maxWidth, constraints.maxHeight);

                return GestureDetector(
                  onPanStart: (d) => setState(() => points.add(d.localPosition)),
                  onPanUpdate: (d) => setState(() => points.add(d.localPosition)),
                  onTapDown: (d) => setState(() => points.add(d.localPosition)),
                  child: AnimatedBuilder(
                    animation: pulseCtrl,
                    builder: (_, __) {
                      if (showBalloons) {
                        for (final b in balloons) {
                          b.y -= b.speed * (isPulsing ? 1.6 : 1.0);
                          if (b.y < -0.2) b.y = 1.4;
                        }
                      }

                      return CustomPaint(
                        size: canvasSize,
                        painter: ValentinePainter(
                          selected: selected,
                          points: List.of(points),
                          scale: isPulsing ? pulse.value : 1.0,
                          t: pulseCtrl.value,
                          showBalloons: showBalloons,
                          balloons: List.of(balloons),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ValentinePainter extends CustomPainter {
  ValentinePainter({
    required this.selected,
    required this.points,
    required this.scale,
    required this.t,
    required this.showBalloons,
    required this.balloons,
  });

  final EmojiType selected;
  final List<Offset> points;
  final double scale;
  final double t;
  final bool showBalloons;
  final List<_Balloon> balloons;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          Colors.pink.shade100,
          Colors.red.shade200,
          Colors.red.shade400,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final center = Offset(size.width / 2, size.height / 2);

    _drawHeart(
      canvas: canvas,
      center: center,
      size: 230,
      fill: null,
      stroke: Paint()
        ..color = Colors.white.withOpacity(0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
      scale: 1.0,
    );

    for (final p in points) {
      _drawMiniHeart(canvas, p, 18);
    }

    final heartFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: selected == EmojiType.party
            ? [const Color(0xFFFFB3C7), const Color(0xFFE91E63)]
            : [const Color(0xFFFF5A7A), const Color(0xFFD81B60)],
      ).createShader(Rect.fromCenter(center: center, width: 280, height: 280))
      ..style = PaintingStyle.fill;

    _drawHeart(
      canvas: canvas,
      center: center,
      size: 260,
      fill: heartFill,
      stroke: Paint()
        ..color = Colors.white.withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
      scale: scale,
    );

    _drawFace(canvas, center, selected);

    if (selected == EmojiType.party) {
      _drawPartyHat(canvas, center);
      _drawConfetti(canvas, center, t);
    }

    _drawSparkles(canvas, center, t);

    if (showBalloons) {
      _drawBalloons(canvas, size, balloons, t);
    }
  }

  void _drawHeart({
    required Canvas canvas,
    required Offset center,
    required double size,
    Paint? fill,
    Paint? stroke,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale, scale);
    canvas.translate(-center.dx, -center.dy);

    final w = size;
    final h = size;
    final top = center.dy - h * 0.35;

    final path = Path()
      ..moveTo(center.dx, center.dy + h * 0.28)
      ..cubicTo(center.dx + w * 0.50, center.dy - h * 0.05,
          center.dx + w * 0.25, top, center.dx, center.dy - h * 0.12)
      ..cubicTo(center.dx - w * 0.25, top, center.dx - w * 0.50,
          center.dy - h * 0.05, center.dx, center.dy + h * 0.28)
      ..close();

    if (fill != null) canvas.drawPath(path, fill);
    if (stroke != null) canvas.drawPath(path, stroke);

    canvas.restore();
  }

  void _drawMiniHeart(Canvas canvas, Offset p, double s) {
    final mini = Path()
      ..moveTo(p.dx, p.dy + s * 0.45)
      ..cubicTo(p.dx + s * 0.8, p.dy + s * 0.05, p.dx + s * 0.35,
          p.dy - s * 0.7, p.dx, p.dy - s * 0.2)
      ..cubicTo(p.dx - s * 0.35, p.dy - s * 0.7, p.dx - s * 0.8,
          p.dy + s * 0.05, p.dx, p.dy + s * 0.45)
      ..close();

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    canvas.drawPath(mini, paint);
  }

  void _drawFace(Canvas canvas, Offset center, EmojiType type) {
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = Colors.black.withOpacity(0.7);

    canvas.drawCircle(Offset(center.dx - 55, center.dy - 20), 16, eyePaint);
    canvas.drawCircle(Offset(center.dx + 55, center.dy - 20), 16, eyePaint);
    canvas.drawCircle(Offset(center.dx - 55, center.dy - 18), 6, pupilPaint);
    canvas.drawCircle(Offset(center.dx + 55, center.dy - 18), 6, pupilPaint);

    final mouthPaint = Paint()
      ..color = Colors.black.withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final mouthRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + 40),
      width: 110,
      height: 70,
    );

    canvas.drawArc(mouthRect, 0.15, 2.85, false, mouthPaint);

    if (type == EmojiType.sweet) {
      final blush = Paint()..color = Colors.white.withOpacity(0.25);
      canvas.drawCircle(Offset(center.dx - 85, center.dy + 15), 14, blush);
      canvas.drawCircle(Offset(center.dx + 85, center.dy + 15), 14, blush);
    }
  }

  void _drawPartyHat(Canvas canvas, Offset center) {
    final hatPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;

    final hatPath = Path()
      ..moveTo(center.dx, center.dy - 170)
      ..lineTo(center.dx - 70, center.dy - 70)
      ..lineTo(center.dx + 70, center.dy - 70)
      ..close();
    canvas.drawPath(hatPath, hatPaint);

    final stripePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - 45, center.dy - 105),
      Offset(center.dx + 45, center.dy - 85),
      stripePaint,
    );

    canvas.drawCircle(
      Offset(center.dx, center.dy - 170),
      14,
      Paint()..color = Colors.white,
    );
  }

  void _drawConfetti(Canvas canvas, Offset center, double t) {
    final confettiPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 18; i++) {
      final ang = (i * 20.0) * pi / 180.0;
      final r = 160 + (i % 3) * 18;
      final wobble = sin(t * 2 * pi + i) * 8;

      final p = Offset(
        center.dx + cos(ang) * r + wobble,
        center.dy + sin(ang) * r + wobble,
      );

      if (i.isEven) {
        confettiPaint.color = Colors.white.withOpacity(0.9);
        canvas.drawCircle(p, 6, confettiPaint);
      } else {
        confettiPaint.color = Colors.yellow.withOpacity(0.9);
        final tri = Path()
          ..moveTo(p.dx, p.dy - 7)
          ..lineTo(p.dx - 6, p.dy + 6)
          ..lineTo(p.dx + 6, p.dy + 6)
          ..close();
        canvas.drawPath(tri, confettiPaint);
      }
    }
  }

  void _drawSparkles(Canvas canvas, Offset center, double t) {
    final sparklePaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 10; i++) {
      final ang = (i * 36.0) * pi / 180.0;
      final baseR = 190 + 10 * sin(t * 2 * pi + i);
      final p = Offset(
        center.dx + cos(ang) * baseR,
        center.dy + sin(ang) * baseR,
      );

      canvas.drawLine(
          Offset(p.dx - 8, p.dy), Offset(p.dx + 8, p.dy), sparklePaint);
      canvas.drawLine(
          Offset(p.dx, p.dy - 8), Offset(p.dx, p.dy + 8), sparklePaint);

      canvas.drawCircle(
        p,
        2.8,
        Paint()..color = Colors.white.withOpacity(0.7),
      );
    }
  }

  void _drawBalloons(
      Canvas canvas, Size size, List<_Balloon> balloons, double t) {
    final outline = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < balloons.length; i++) {
      final b = balloons[i];
      final x = b.x * size.width;
      final wobble = sin(t * 2 * pi + b.wobbleSeed) * 10;
      final y = b.y * size.height + wobble;

      final r = 26.0 + (i % 3) * 3.0;
      final body = Rect.fromCenter(
        center: Offset(x, y),
        width: r * 1.6,
        height: r * 2.0,
      );

      final fill = Paint()
        ..color = (i % 2 == 0 ? Colors.pink : Colors.red).withOpacity(0.55);

      canvas.drawOval(body, fill);
      canvas.drawOval(body, outline);

      final stringPaint = Paint()
        ..color = Colors.white.withOpacity(0.55)
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(x, y + r),
        Offset(x + sin(t * 2 * pi + i) * 8, y + r + 55),
        stringPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ValentinePainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.points.length != points.length ||
      oldDelegate.scale != scale ||
      oldDelegate.t != t ||
      oldDelegate.showBalloons != showBalloons ||
      oldDelegate.balloons.length != balloons.length;
}

class _Balloon {
  _Balloon({
    required this.x,
    required this.y,
    required this.speed,
    required this.wobbleSeed,
  });

  double x;
  double y;
  double speed;
  double wobbleSeed;
}
