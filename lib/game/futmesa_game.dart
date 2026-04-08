import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/ball_component.dart';
import 'components/player_component.dart';

class FutmesaGame extends FlameGame with KeyboardEvents {
  late PlayerComponent blueFront;
  late PlayerComponent blueBack;
  late PlayerComponent redFront;
  late PlayerComponent redBack;
  late BallComponent ball;

  final ValueNotifier<int> hudNotifier = ValueNotifier<int>(0);

  int blueScore = 0;
  int redScore = 0;

  int blueTouches = 0;
  int redTouches = 0;

  int blueBounces = 0;
  int redBounces = 0;

  bool movingLeftPressed = false;
  bool movingRightPressed = false;

  TeamSide currentBallSide = TeamSide.blue;
  TeamSide? lastTouchTeam;

  bool matchEnded = false;
  int matchTime = 90;
  double _timeAccumulator = 0;

  final int targetScore = 7;

  String statusText = 'Prepare o saque';
  String winnerText = '';

  bool isServePhase = true;
  TeamSide servingTeam = TeamSide.blue;
  bool serveNeedsOpponentBounce = true;
  bool serveOpponentBounceDone = false;
  bool serveServerTouchedBall = false;
  double botServeDelay = 0.9;
  double _botServeTimer = 0;

  double servePower = 0.15;
  bool _servePowerIncreasing = true;
  final double servePowerSpeed = 0.9;

  final double groundY = 520;

  final double tableWidth = 360;
  final double tableHeight = 70;
  final double tableTopThickness = 12;

  final double playerWidth = 52;
  final double playerHeight = 88;

  final double netWidth = 6;
  final double netHeight = 22;

  double get tableLeft => (size.x - tableWidth) / 2;
  double get tableRight => tableLeft + tableWidth;
  double get tableTopY => groundY - tableHeight;
  double get tableFrontY => tableTopY + tableTopThickness;
  double get netX => (size.x / 2) - (netWidth / 2);
  double get netTop => tableTopY - netHeight;

  String get formattedTime {
    final minutes = (matchTime ~/ 60).toString().padLeft(2, '0');
    final seconds = (matchTime % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildArena();
    _createPlayers();
    _createBall();
    _updateHud();
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final bool leftPressed =
        keysPressed.contains(LogicalKeyboardKey.keyA) ||
        keysPressed.contains(LogicalKeyboardKey.arrowLeft);

    final bool rightPressed =
        keysPressed.contains(LogicalKeyboardKey.keyD) ||
        keysPressed.contains(LogicalKeyboardKey.arrowRight);

    movingLeftPressed = leftPressed;
    movingRightPressed = rightPressed;

    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.keyW ||
          event.logicalKey == LogicalKeyboardKey.arrowUp) {
        jump();
        return KeyEventResult.handled;
      }

      if (event.logicalKey == LogicalKeyboardKey.space) {
        kick();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.handled;
  }

  void _buildArena() {
    add(
      RectangleComponent(
        position: Vector2.zero(),
        size: size,
        paint: Paint()..color = const Color(0xFF0C1420),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(0, 0),
        size: Vector2(size.x, groundY),
        paint: Paint()..color = const Color(0xFF162635),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(0, groundY),
        size: Vector2(size.x, size.y - groundY),
        paint: Paint()..color = const Color(0xFF14181D),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableLeft, tableTopY),
        size: Vector2(tableWidth, tableTopThickness),
        paint: Paint()..color = const Color(0xFF1D8DB1),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableLeft, tableTopY),
        size: Vector2(tableWidth, 2),
        paint: Paint()..color = const Color(0xFF91EEFF),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableLeft, tableFrontY),
        size: Vector2(tableWidth, tableHeight - tableTopThickness),
        paint: Paint()..color = const Color(0xFF0F5670),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(size.x / 2 - 1.5, tableTopY),
        size: Vector2(3, tableTopThickness),
        paint: Paint()..color = Colors.white70,
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(netX, netTop),
        size: Vector2(netWidth, netHeight),
        paint: Paint()..color = Colors.white,
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(netX - 3, netTop),
        size: Vector2(netWidth + 6, 3),
        paint: Paint()..color = const Color(0xFFF0F0F0),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableLeft + 30, groundY - 24),
        size: Vector2(16, 24),
        paint: Paint()..color = const Color(0xFF4A5560),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableRight - 46, groundY - 24),
        size: Vector2(16, 24),
        paint: Paint()..color = const Color(0xFF4A5560),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(tableLeft + 18, groundY + 2),
        size: Vector2(tableWidth - 36, 8),
        paint: Paint()..color = Colors.black.withOpacity(0.18),
      ),
    );
  }

  void _createPlayers() {
    blueFront = PlayerComponent(
      position: Vector2(tableLeft - 120, groundY - playerHeight),
      size: Vector2(playerWidth, playerHeight),
      paintStyle: Paint()..color = Colors.cyanAccent,
      team: TeamSide.blue,
      isHuman: true,
      role: 'front',
      isControlled: true,
    );

    blueBack = PlayerComponent(
      position: Vector2(tableLeft - 200, groundY - playerHeight),
      size: Vector2(playerWidth, playerHeight),
      paintStyle: Paint()..color = Colors.blueAccent,
      team: TeamSide.blue,
      isHuman: false,
      role: 'back',
    );

    redFront = PlayerComponent(
      position: Vector2(tableRight + 68, groundY - playerHeight),
      size: Vector2(playerWidth, playerHeight),
      paintStyle: Paint()..color = Colors.redAccent,
      team: TeamSide.red,
      isHuman: false,
      role: 'front',
      isControlled: true,
    );

    redBack = PlayerComponent(
      position: Vector2(tableRight + 148, groundY - playerHeight),
      size: Vector2(playerWidth, playerHeight),
      paintStyle: Paint()..color = Colors.deepOrange,
      team: TeamSide.red,
      isHuman: false,
      role: 'back',
    );

    addAll([blueFront, blueBack, redFront, redBack]);
  }

  void _createBall() {
    ball = BallComponent(
      position: Vector2(size.x / 2, tableTopY - 50),
      radius: 14,
    );
    resetBall(servingTeam: TeamSide.blue);
    add(ball);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (matchEnded) return;

    _updateClock(dt);
    _handleHumanInput();
    _handleServeLogic(dt);

    _handleAI(blueBack);
    _handleAI(redFront);
    _handleAI(redBack);

    _applyPlayerBounds(blueFront, TeamSide.blue, frontPlayer: true);
    _applyPlayerBounds(blueBack, TeamSide.blue, frontPlayer: false);
    _applyPlayerBounds(redFront, TeamSide.red, frontPlayer: true);
    _applyPlayerBounds(redBack, TeamSide.red, frontPlayer: false);

    _handleBallPhysics();
    _handleBallSideTransition();

    _handlePlayerBallCollision(blueFront);
    _handlePlayerBallCollision(blueBack);
    _handlePlayerBallCollision(redFront);
    _handlePlayerBallCollision(redBack);

    _checkBounceRules();
    _checkVictoryConditions();
  }

  void _updateClock(double dt) {
    _timeAccumulator += dt;
    if (_timeAccumulator >= 1) {
      _timeAccumulator = 0;
      if (matchTime > 0) {
        matchTime--;
        _updateHud();
      } else {
        matchEnded = true;
        if (blueScore > redScore) {
          winnerText = 'Time Azul venceu';
        } else if (redScore > blueScore) {
          winnerText = 'Time Vermelho venceu';
        } else {
          winnerText = 'Empate';
        }
        _updateHud();
      }
    }
  }

  void _handleHumanInput() {
    if (movingLeftPressed && !movingRightPressed) {
      blueFront.moveLeft();
    } else if (movingRightPressed && !movingLeftPressed) {
      blueFront.moveRight();
    } else {
      blueFront.stopHorizontal();
    }
  }

  void _handleServeLogic(double dt) {
    if (!isServePhase || matchEnded) return;

    _updateServePower(dt);

    if (!serveServerTouchedBall) {
      if (servingTeam == TeamSide.blue) {
        ball.position = Vector2(
          blueFront.position.x + 30,
          blueFront.position.y + 18,
        );
      } else {
        ball.position = Vector2(
          redFront.position.x + 22,
          redFront.position.y + 18,
        );

        _botServeTimer += dt;
        if (_botServeTimer >= botServeDelay) {
          _executeBotServe();
        }
      }
    } else {
      _botServeTimer = 0;
    }
  }

  void _updateServePower(double dt) {
    if (serveServerTouchedBall) return;

    if (_servePowerIncreasing) {
      servePower += servePowerSpeed * dt;
      if (servePower >= 1) {
        servePower = 1;
        _servePowerIncreasing = false;
      }
    } else {
      servePower -= servePowerSpeed * dt;
      if (servePower <= 0.12) {
        servePower = 0.12;
        _servePowerIncreasing = true;
      }
    }

    _updateHud();
  }

  void _executeBotServe() {
    if (!isServePhase || servingTeam != TeamSide.red || serveServerTouchedBall) {
      return;
    }

    serveServerTouchedBall = true;

    final double power = 0.58;
    ball.velocity.x = -120 - (power * 70);
    ball.velocity.y = -85 - (power * 55);

    statusText = 'Saque do Vermelho em andamento';
    _updateHud();
  }

  void _handleAI(PlayerComponent player) {
    final playerCenter = player.position.x + player.size.x / 2;
    double targetX;

    if (isServePhase) {
      if (player.team == TeamSide.blue) {
        targetX = player.role == 'front' ? tableLeft - 110 : tableLeft - 190;
      } else {
        targetX = player.role == 'front' ? tableRight + 70 : tableRight + 150;
      }
    } else {
      final bool ballOnSameSide = player.team == currentBallSide;

      if (ballOnSameSide) {
        if (player.team == TeamSide.blue) {
          targetX = min(ball.position.x, tableLeft - 40);
        } else {
          targetX = max(ball.position.x, tableRight + 40);
        }
      } else {
        if (player.team == TeamSide.blue) {
          targetX = player.role == 'front' ? tableLeft - 110 : tableLeft - 190;
        } else {
          targetX = player.role == 'front' ? tableRight + 70 : tableRight + 150;
        }
      }
    }

    if (targetX < playerCenter - 8) {
      player.moveLeft();
    } else if (targetX > playerCenter + 8) {
      player.moveRight();
    } else {
      player.stopHorizontal();
    }

    if (!isServePhase &&
        (ball.position.x - playerCenter).abs() < 60 &&
        ball.position.y < player.position.y - 10 &&
        player.isOnGround) {
      player.jump();
    }
  }

  void _applyPlayerBounds(
    PlayerComponent p,
    TeamSide team, {
    required bool frontPlayer,
  }) {
    double minX;
    double maxX;

    if (team == TeamSide.blue) {
      if (frontPlayer) {
        minX = 20;
        maxX = tableLeft - p.size.x - 18;
      } else {
        minX = 0;
        maxX = tableLeft - p.size.x - 90;
      }
    } else {
      if (frontPlayer) {
        minX = tableRight + 18;
        maxX = size.x - p.size.x - 20;
      } else {
        minX = tableRight + 90;
        maxX = size.x - p.size.x;
      }
    }

    if (p.position.x < minX) p.position.x = minX;
    if (p.position.x > maxX) p.position.x = maxX;

    if (p.position.y + p.size.y >= groundY) {
      p.position.y = groundY - p.size.y;
      p.velocity.y = 0;
      p.isOnGround = true;
    }
  }

  void _handleBallPhysics() {
    final r = ball.radius;

    if (ball.position.y - r <= 0) {
      ball.position.y = r;
      ball.velocity.y *= -0.55;
    }

    final bool overTable =
        ball.position.x >= tableLeft && ball.position.x <= tableRight;
    final double collisionY = overTable ? tableTopY : groundY;

    if (ball.position.y + r >= collisionY) {
      ball.position.y = collisionY - r;

      if (overTable) {
        ball.velocity.y *= -0.34;
        ball.velocity.x *= 0.94;

        final bounceSide =
            ball.position.x < size.x / 2 ? TeamSide.blue : TeamSide.red;

        if (bounceSide == TeamSide.blue) {
          blueBounces++;
        } else {
          redBounces++;
        }

        _processServeBounceRule(bounceSide);
      } else {
        final TeamSide scorer =
            ball.position.x < size.x / 2 ? TeamSide.red : TeamSide.blue;

        if (scorer == TeamSide.blue) {
          blueScore++;
          statusText = 'Bola caiu no chão do Vermelho';
          _afterPoint(servingTeam: TeamSide.blue);
        } else {
          redScore++;
          statusText = 'Bola caiu no chão do Azul';
          _afterPoint(servingTeam: TeamSide.red);
        }
        return;
      }

      if (ball.velocity.y.abs() < 12) {
        ball.velocity.y = 0;
      }

      _updateHud();
    }

    if (ball.position.x - r <= 0) {
      redScore++;
      statusText = 'Bola saiu no lado Azul';
      _afterPoint(servingTeam: TeamSide.red);
      return;
    }

    if (ball.position.x + r >= size.x) {
      blueScore++;
      statusText = 'Bola saiu no lado Vermelho';
      _afterPoint(servingTeam: TeamSide.blue);
      return;
    }

    final overlapsNetX =
        ball.position.x + r > netX && ball.position.x - r < netX + netWidth;
    final overlapsNetY =
        ball.position.y + r > netTop && ball.position.y - r < tableTopY;

    if (overlapsNetX && overlapsNetY) {
      if (ball.position.x < size.x / 2) {
        ball.position.x = netX - r;
      } else {
        ball.position.x = netX + netWidth + r;
      }
      ball.velocity.x *= -0.62;
      ball.velocity.y *= 0.88;
    }
  }

  void _processServeBounceRule(TeamSide bounceSide) {
    if (!isServePhase) return;
    if (!serveNeedsOpponentBounce) return;
    if (!serveServerTouchedBall) return;

    final TeamSide opponentSide =
        servingTeam == TeamSide.blue ? TeamSide.red : TeamSide.blue;

    if (bounceSide == opponentSide) {
      serveOpponentBounceDone = true;
      serveNeedsOpponentBounce = false;
      isServePhase = false;
      blueTouches = 0;
      redTouches = 0;
      blueBounces = 0;
      redBounces = 0;
      statusText = 'Saque válido';
      _updateHud();
      return;
    }

    if (bounceSide == servingTeam) {
      final TeamSide scorer = opponentSide;
      if (scorer == TeamSide.blue) {
        blueScore++;
      } else {
        redScore++;
      }
      statusText = 'Saque inválido';
      _afterPoint(servingTeam: scorer);
    }
  }

  void _handleBallSideTransition() {
    final TeamSide newSide =
        ball.position.x < size.x / 2 ? TeamSide.blue : TeamSide.red;

    if (newSide != currentBallSide) {
      currentBallSide = newSide;

      if (!isServePhase) {
        if (newSide == TeamSide.blue) {
          blueTouches = 0;
          blueBounces = 0;
          statusText = 'Azul recebendo';
        } else {
          redTouches = 0;
          redBounces = 0;
          statusText = 'Vermelho recebendo';
        }
      }

      _updateHud();
    }
  }

  void _handlePlayerBallCollision(PlayerComponent p) {
    final playerCenter = Vector2(
      p.position.x + p.size.x / 2,
      p.position.y + p.size.y / 2,
    );

    final diff = ball.position - playerCenter;
    final distance = diff.length;
    final minDistance = ball.radius + (max(p.size.x, p.size.y) * 0.38);

    if (distance >= minDistance || distance == 0) return;

    final normal = diff.normalized();
    ball.position = playerCenter + normal * minDistance;

    if (isServePhase) {
      if (p.team != servingTeam) return;
      if (p != _serverPlayer()) return;

      serveServerTouchedBall = true;
      statusText = servingTeam == TeamSide.blue
          ? 'Saque do Azul em andamento'
          : 'Saque do Vermelho em andamento';
    } else {
      if (p.team == TeamSide.blue) {
        blueTouches++;
        redTouches = 0;
        statusText = 'Toque Azul: $blueTouches/3';

        if (blueTouches > 3) {
          redScore++;
          statusText = '4 toques do Azul';
          _afterPoint(servingTeam: TeamSide.red);
          return;
        }
      } else {
        redTouches++;
        blueTouches = 0;
        statusText = 'Toque Vermelho: $redTouches/3';

        if (redTouches > 3) {
          blueScore++;
          statusText = '4 toques do Vermelho';
          _afterPoint(servingTeam: TeamSide.blue);
          return;
        }
      }
    }

    lastTouchTeam = p.team;

    double horizontalForce;
    if (p.team == TeamSide.blue) {
      horizontalForce = p.role == 'front' ? 185 : 150;
    } else {
      horizontalForce = p.role == 'front' ? -185 : -150;
    }

    if (isServePhase) {
      horizontalForce = p.team == TeamSide.blue ? 165 : -165;
    }

    ball.velocity.x = horizontalForce + normal.x * 10;
    ball.velocity.y = isServePhase ? -110 : -145 + normal.y * 24;

    if (p.isHuman) {
      if (movingRightPressed) ball.velocity.x += 22;
      if (movingLeftPressed) ball.velocity.x -= 22;
    }

    if (!isServePhase) {
      if (p.team == TeamSide.blue) {
        blueBounces = 0;
      } else {
        redBounces = 0;
      }
    }

    _updateHud();
  }

  PlayerComponent _serverPlayer() {
    return servingTeam == TeamSide.blue ? blueFront : redFront;
  }

  void _checkBounceRules() {
    if (isServePhase) return;

    if (blueBounces > 1) {
      redScore++;
      statusText = '2 quiques na mesa Azul';
      _afterPoint(servingTeam: TeamSide.red);
      return;
    }

    if (redBounces > 1) {
      blueScore++;
      statusText = '2 quiques na mesa Vermelha';
      _afterPoint(servingTeam: TeamSide.blue);
      return;
    }
  }

  void _checkVictoryConditions() {
    if (blueScore >= targetScore) {
      matchEnded = true;
      winnerText = 'Time Azul venceu';
      _updateHud();
      return;
    }

    if (redScore >= targetScore) {
      matchEnded = true;
      winnerText = 'Time Vermelho venceu';
      _updateHud();
    }
  }

  void _afterPoint({required TeamSide servingTeam}) {
    _updateHud();
    if (!matchEnded) {
      resetRound(servingTeam: servingTeam);
    }
  }

  void resetRound({required TeamSide servingTeam}) {
    blueTouches = 0;
    redTouches = 0;
    blueBounces = 0;
    redBounces = 0;
    currentBallSide = servingTeam;
    lastTouchTeam = null;

    this.servingTeam = servingTeam;
    isServePhase = true;
    serveNeedsOpponentBounce = true;
    serveOpponentBounceDone = false;
    serveServerTouchedBall = false;
    _botServeTimer = 0;
    servePower = 0.15;
    _servePowerIncreasing = true;

    statusText =
        servingTeam == TeamSide.blue ? 'Saque do Azul' : 'Saque do Vermelho';

    blueFront.position = Vector2(tableLeft - 120, groundY - playerHeight);
    blueFront.velocity.setZero();

    blueBack.position = Vector2(tableLeft - 200, groundY - playerHeight);
    blueBack.velocity.setZero();

    redFront.position = Vector2(tableRight + 68, groundY - playerHeight);
    redFront.velocity.setZero();

    redBack.position = Vector2(tableRight + 148, groundY - playerHeight);
    redBack.velocity.setZero();

    resetBall(servingTeam: servingTeam);
    _updateHud();
  }

  void resetBall({required TeamSide servingTeam}) {
    final server = servingTeam == TeamSide.blue ? blueFront : redFront;
    final offsetX = servingTeam == TeamSide.blue ? 32.0 : 20.0;

    ball.position = Vector2(
      server.position.x + offsetX,
      server.position.y + 18,
    );
    ball.velocity.setZero();
  }

  void restartMatch() {
    blueScore = 0;
    redScore = 0;
    blueTouches = 0;
    redTouches = 0;
    blueBounces = 0;
    redBounces = 0;
    currentBallSide = TeamSide.blue;
    lastTouchTeam = null;
    matchEnded = false;
    matchTime = 90;
    _timeAccumulator = 0;
    winnerText = '';
    resetRound(servingTeam: TeamSide.blue);
    _updateHud();
  }

  void _updateHud() {
    hudNotifier.value++;
  }

  void moveLeft(bool pressed) {
    movingLeftPressed = pressed;
  }

  void moveRight(bool pressed) {
    movingRightPressed = pressed;
  }

  void jump() {
    if (!matchEnded && !isServePhase) {
      blueFront.jump();
    }
  }

  void kick() {
    if (matchEnded) return;

    if (isServePhase) {
      if (servingTeam != TeamSide.blue) return;
      if (serveServerTouchedBall) return;

      final double power = servePower.clamp(0.12, 1.0);
      final double vx = 110 + (power * 95);
      final double vy = -(70 + (power * 80));

      ball.velocity.x = vx;
      ball.velocity.y = vy;

      serveServerTouchedBall = true;
      statusText = 'Saque do Azul em andamento';
      _updateHud();
      return;
    }

    final playerCenter = Vector2(
      blueFront.position.x + blueFront.size.x / 2,
      blueFront.position.y + blueFront.size.y / 2,
    );

    final dx = ball.position.x - playerCenter.x;
    final dy = ball.position.y - playerCenter.y;

    if (dx.abs() < 95 && dy.abs() < 90) {
      ball.velocity.x += dx >= 0 ? 105 : -105;
      ball.velocity.y -= 72;
    }
  }
}