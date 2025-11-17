import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../games/snake/snake_game.dart';
import '../games/tetris/tetris_game.dart';

class GameDetailScreen extends StatelessWidget {
  final String gameId;
  
  const GameDetailScreen({
    super.key,
    required this.gameId,
  });

  @override
  Widget build(BuildContext context) {
    final gameController = Get.find<GameController>();
    final game = gameController.getGameById(gameId);
    
    if (game == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('游戏不存在')),
        body: const Center(child: Text('游戏不存在')),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(game.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: _buildGameWidget(context, gameId),
    );
  }
  
  Widget _buildGameWidget(BuildContext context, String gameId) {
    switch (gameId) {
      case 'snake':
        return const SnakeGameWidget();
      case 'tetris':
        return const TetrisGameWidget();
      case 'pong':
        return const Center(
          child: Text('乒乓球游戏开发中...'),
        );
      default:
        return const Center(
          child: Text('游戏未实现'),
        );
    }
  }
}

