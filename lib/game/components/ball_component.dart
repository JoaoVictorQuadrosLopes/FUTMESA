import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class BallComponent extends CircleComponent {
  BallComponent({
    required Vector2 position,
    required double radius,
  }) : super(
          position: position,
          radius: radius,
          paint: Paint()..color = Colors.orangeAccent,
          anchor: Anchor.center,
        );

  final Vector2 velocity = Vector2.zero();
  double gravity = 620;

  @override
  void update(double dt) {
    super.update(dt);
    velocity.y += gravity * dt;
    position += velocity * dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final detailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white70;

    canvas.drawCircle(
      Offset(radius, radius),
      radius - 3,
      detailPaint,
    );
  }
}