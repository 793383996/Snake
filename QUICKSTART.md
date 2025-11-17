# 快速开始指南

## 安装依赖

首先，确保你已经安装了Flutter SDK（版本 >= 3.0.0）。

然后运行以下命令安装项目依赖：

```bash
flutter pub get
```

## 运行项目

### 在Web浏览器中运行
```bash
flutter run -d chrome
```

### 在Windows上运行
```bash
flutter run -d windows
```

### 在Android设备/模拟器上运行
```bash
flutter run
```

## 项目结构说明

```
lib/
├── main.dart                    # 应用入口，初始化GetX控制器
├── models/                      # 数据模型
│   └── game_model.dart           # 游戏数据模型
├── controllers/                  # 状态管理（使用GetX）
│   ├── game_controller.dart     # 游戏列表和当前游戏状态
│   └── settings_controller.dart # 应用设置（主题、音效等）
├── routes/                       # 路由配置
│   └── app_pages.dart           # 使用GetX管理路由
├── screens/                     # 页面
│   ├── home_screen.dart         # 首页
│   ├── game_list_screen.dart    # 游戏列表页
│   ├── game_detail_screen.dart  # 游戏详情/游戏页面
│   └── settings_screen.dart     # 设置页面
├── widgets/                     # 可复用组件
│   └── game_card.dart          # 游戏卡片组件
└── games/                       # 游戏实现
    ├── base_game_widget.dart    # 游戏基础Widget抽象类
    └── snake/                   # 贪吃蛇游戏
        ├── snake_game.dart      # 游戏Widget
        └── snake_game_engine.dart # 游戏引擎（使用Flame）
```

## 添加新游戏

### 步骤1：创建游戏引擎

在 `lib/games/你的游戏名/` 目录下创建游戏引擎文件：

```dart
// lib/games/tetris/tetris_game_engine.dart
import 'package:flame/game.dart';

class TetrisGameEngine extends FlameGame {
  // 实现你的游戏逻辑
}
```

### 步骤2：创建游戏Widget

```dart
// lib/games/tetris/tetris_game.dart
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../base_game_widget.dart';
import 'tetris_game_engine.dart';

class TetrisGameWidget extends BaseGameWidget {
  const TetrisGameWidget({super.key});

  @override
  State<TetrisGameWidget> createState() => _TetrisGameWidgetState();
}

class _TetrisGameWidgetState extends BaseGameState<TetrisGameWidget> {
  late TetrisGameEngine _gameEngine;
  
  @override
  void initState() {
    super.initState();
    _gameEngine = TetrisGameEngine();
  }
  
  @override
  Widget build(BuildContext context) {
    return GameWidget<TetrisGameEngine>.controlled(
      gameFactory: () => _gameEngine,
    );
  }
  
  @override
  void onGameStart() {
    _gameEngine.resumeEngine();
  }
  
  @override
  void onGamePause() {
    _gameEngine.pauseEngine();
  }
  
  @override
  void onGameReset() {
    _gameEngine.reset();
  }
}
```

### 步骤3：注册游戏

在 `lib/providers/game_provider.dart` 的 `_initializeGames()` 方法中添加：

```dart
GameModel(
  id: 'tetris',
  name: '俄罗斯方块',
  description: '经典俄罗斯方块游戏',
  icon: '🧩',
  category: GameCategory.puzzle,
  difficulty: Difficulty.medium,
),
```

### 步骤4：添加路由

在 `lib/screens/game_detail_screen.dart` 的 `_buildGameWidget()` 方法中添加：

```dart
case 'tetris':
  return const TetrisGameWidget();
```

## 常用库说明

### Flame - 游戏引擎
- 用于2D游戏开发
- 提供游戏循环、渲染、物理等功能
- 文档：https://docs.flame-engine.org/

### GetX - 状态管理和路由（一体化解决方案）
- 高性能的状态管理框架
- 内置路由管理系统
- 响应式编程，自动更新UI
- 依赖注入功能
- 更少的代码，更好的性能

### SharedPreferences - 本地存储
- 用于保存用户设置、游戏分数等
- 跨平台持久化存储

### AudioPlayers - 音频播放
- 播放游戏音效和背景音乐
- 支持多种音频格式

## 开发建议

1. **游戏开发**：使用Flame引擎，参考 `snake_game_engine.dart` 的实现
2. **状态管理**：使用GetX的GetxController管理全局状态，使用Obx()包裹需要响应式更新的Widget
3. **路由导航**：使用GetX的路由系统（Get.toNamed()、Get.back()等）
4. **UI设计**：遵循Material Design 3设计规范
5. **性能优化**：注意游戏循环的性能，避免不必要的重绘；GetX的响应式更新只更新需要的Widget
6. **平台适配**：测试不同平台的兼容性

## 下一步

- 实现更多游戏（俄罗斯方块、乒乓球等）
- 添加游戏排行榜功能
- 实现成就系统
- 优化UI/UX设计
- 添加游戏教程

## 获取帮助

- Flutter官方文档：https://flutter.dev/docs
- Flame游戏引擎文档：https://docs.flame-engine.org/
- 项目Issues：在GitHub上提交问题

