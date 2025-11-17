import 'package:get/get.dart';
import '../models/game_model.dart';

class GameController extends GetxController {
  final RxList<GameModel> _games = <GameModel>[].obs;
  final Rx<GameModel?> _currentGame = Rx<GameModel?>(null);
  final RxInt _highScore = 0.obs;
  
  List<GameModel> get games => _games;
  GameModel? get currentGame => _currentGame.value;
  int get highScore => _highScore.value;
  
  @override
  void onInit() {
    super.onInit();
    _initializeGames();
  }
  
  void _initializeGames() {
    _games.value = [
      GameModel(
        id: 'snake',
        name: '贪吃蛇',
        description: '经典贪吃蛇游戏',
        icon: '🐍',
        category: GameCategory.arcade,
        difficulty: Difficulty.easy,
      ),
      GameModel(
        id: 'tetris',
        name: '俄罗斯方块',
        description: '经典俄罗斯方块游戏',
        icon: '🧩',
        category: GameCategory.puzzle,
        difficulty: Difficulty.medium,
      ),
      GameModel(
        id: 'pong',
        name: '乒乓球',
        description: '经典乒乓球游戏',
        icon: '🏓',
        category: GameCategory.arcade,
        difficulty: Difficulty.easy,
      ),
      // 可以继续添加更多游戏
    ];
  }
  
  void setCurrentGame(GameModel game) {
    _currentGame.value = game;
  }
  
  void updateHighScore(int score) {
    if (score > _highScore.value) {
      _highScore.value = score;
    }
  }
  
  GameModel? getGameById(String id) {
    try {
      return _games.firstWhere((game) => game.id == id);
    } catch (e) {
      return null;
    }
  }
}

