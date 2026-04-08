import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../../../game/futmesa_game.dart';

class MatchPage extends StatefulWidget {
  const MatchPage({super.key});

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  late final FutmesaGame game;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    game = FutmesaGame();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    game.hudNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Focus(
        autofocus: true,
        focusNode: _focusNode,
        child: Stack(
          children: [
            GameWidget<FutmesaGame>(
              game: game,
              autofocus: true,
            ),
            Positioned(
              top: 18,
              left: 10,
              child: SafeArea(
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 56,
              right: 56,
              child: SafeArea(
                child: ValueListenableBuilder<int>(
                  valueListenable: game.hudNotifier,
                  builder: (_, __, ___) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _scoreCard(
                              title: 'AZUL',
                              score: game.blueScore,
                              touches: game.blueTouches,
                              bounces: game.blueBounces,
                            ),
                            _centerCard(
                              timeText: game.formattedTime,
                              targetScore: game.targetScore,
                              matchEnded: game.matchEnded,
                              winnerText: game.winnerText,
                            ),
                            _scoreCard(
                              title: 'VERMELHO',
                              score: game.redScore,
                              touches: game.redTouches,
                              bounces: game.redBounces,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                game.statusText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'PC: A/D mover • W pular • Espaço sacar/chutar',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (game.isServePhase)
                          _serveBar(game.servePower),
                      ],
                    );
                  },
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 24,
              child: Row(
                children: [
                  _holdButton(
                    icon: Icons.arrow_left,
                    onTapDown: (_) => game.moveLeft(true),
                    onTapUp: (_) => game.moveLeft(false),
                    onTapCancel: () => game.moveLeft(false),
                  ),
                  const SizedBox(width: 12),
                  _holdButton(
                    icon: Icons.arrow_right,
                    onTapDown: (_) => game.moveRight(true),
                    onTapUp: (_) => game.moveRight(false),
                    onTapCancel: () => game.moveRight(false),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 24,
              child: Row(
                children: [
                  _tapButton(
                    icon: Icons.arrow_upward,
                    onPressed: game.jump,
                  ),
                  const SizedBox(width: 12),
                  _tapButton(
                    icon: Icons.sports_soccer,
                    onPressed: game.kick,
                  ),
                ],
              ),
            ),
            if (game.matchEnded)
              Center(
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: ValueListenableBuilder<int>(
                    valueListenable: game.hudNotifier,
                    builder: (_, __, ___) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Fim de Partida',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            game.winnerText,
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Placar: ${game.blueScore} x ${game.redScore}',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                game.restartMatch();
                                _focusNode.requestFocus();
                              },
                              child: const Text('Jogar Novamente'),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _serveBar(double power) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'Força do Saque',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: power,
              minHeight: 14,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                power < 0.4
                    ? Colors.greenAccent
                    : power < 0.75
                        ? Colors.amber
                        : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreCard({
    required String title,
    required int score,
    required int touches,
    required int bounces,
  }) {
    return Container(
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text('Toques: $touches', style: const TextStyle(fontSize: 12)),
          Text('Quiques: $bounces', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _centerCard({
    required String timeText,
    required int targetScore,
    required bool matchEnded,
    required String winnerText,
  }) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            matchEnded ? winnerText : timeText,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Meta: $targetScore',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _holdButton({
    required IconData icon,
    required GestureTapDownCallback onTapDown,
    required GestureTapUpCallback onTapUp,
    required VoidCallback onTapCancel,
  }) {
    return GestureDetector(
      onTapDown: onTapDown,
      onTapUp: onTapUp,
      onTapCancel: onTapCancel,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: Colors.white, size: 34),
      ),
    );
  }

  Widget _tapButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(0.20),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.greenAccent),
        ),
        child: Icon(icon, color: Colors.white, size: 34),
      ),
    );
  }
}