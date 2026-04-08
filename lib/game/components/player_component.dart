import 'package:flame/components.dart';
import 'package:flutter/material.dart';

enum TeamSide { blue, red }

class PlayerComponent extends RectangleComponent {
  PlayerComponent({
    required Vector2 position,
    required Vector2 size,
    required Paint paintStyle,
    required this.team,
    required this.isHuman,
    required this.role,
    this.isControlled = false,
  }) : super(
          position: position,
          size: size,
          paint: paintStyle,
          anchor: Anchor.topLeft,
        );

  final TeamSide team;
  final bool isHuman;
  final String role;
  final bool isControlled;

  final Vector2 velocity = Vector2.zero();

  double moveSpeed = 190;
  double jumpForce = 320;
  double gravity = 820;
  bool isOnGround = false;

  void moveLeft() {
    velocity.x = -moveSpeed;
  }

  void moveRight() {
    velocity.x = moveSpeed;
  }

  void stopHorizontal() {
    velocity.x = 0;
  }

  void jump() {
    if (isOnGround) {
      velocity.y = -jumpForce;
      isOnGround = false;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (isControlled) {
      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.yellowAccent;

      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        borderPaint,
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    velocity.y += gravity * dt;
    position += velocity * dt;
  }
}