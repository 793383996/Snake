import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../widgets/game_card.dart';

class GameListScreen extends StatelessWidget {
  const GameListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameController = Get.find<GameController>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('所有游戏'),
        centerTitle: true,
      ),
      body: Obx(() => gameController.games.isEmpty
          ? const Center(
              child: Text('暂无游戏'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: gameController.games.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GameCard(game: gameController.games[index]),
                );
              },
            )),
    );
  }
}

