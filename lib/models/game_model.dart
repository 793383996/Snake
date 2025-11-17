enum GameCategory {
  arcade,    // 街机游戏
  puzzle,    // 益智游戏
  action,    // 动作游戏
  strategy,  // 策略游戏
  casual,    // 休闲游戏
}

enum Difficulty {
  easy,
  medium,
  hard,
}

class GameModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final GameCategory category;
  final Difficulty difficulty;
  final String? imagePath;
  
  GameModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.difficulty,
    this.imagePath,
  });
  
  String get categoryName {
    switch (category) {
      case GameCategory.arcade:
        return '街机';
      case GameCategory.puzzle:
        return '益智';
      case GameCategory.action:
        return '动作';
      case GameCategory.strategy:
        return '策略';
      case GameCategory.casual:
        return '休闲';
    }
  }
  
  String get difficultyName {
    switch (difficulty) {
      case Difficulty.easy:
        return '简单';
      case Difficulty.medium:
        return '中等';
      case Difficulty.hard:
        return '困难';
    }
  }
}

