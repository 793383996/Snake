# Flutter 游戏合集 App

一个使用Flutter开发的全平台游戏合集应用，包含多个经典小游戏。

## 功能特性

- 🎮 多款经典游戏（贪吃蛇、俄罗斯方块、乒乓球等）
- 📱 全平台支持（iOS、Android、Web、Windows、macOS、Linux）
- 🎨 现代化UI设计，支持深色/浅色主题
- 🔊 音效和背景音乐支持
- 💾 本地数据存储（游戏设置、最高分等）
- 🎯 游戏难度分级

## 技术栈

- **Flutter** - 跨平台UI框架
- **Flame** - 2D游戏引擎
- **GetX** - 状态管理和路由（高性能一体化解决方案）
- **SharedPreferences** - 本地存储
- **AudioPlayers** - 音频播放

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   └── game_model.dart
├── controllers/              # 状态管理（GetX）
│   ├── game_controller.dart
│   └── settings_controller.dart
├── routes/                   # 路由配置（GetX）
│   └── app_pages.dart
├── screens/                 # 页面
│   ├── home_screen.dart
│   ├── game_list_screen.dart
│   ├── game_detail_screen.dart
│   └── settings_screen.dart
├── widgets/                 # 通用组件
│   └── game_card.dart
└── games/                   # 游戏实现
    ├── base_game_widget.dart
    └── snake/
        ├── snake_game.dart
        └── snake_game_engine.dart
```

## 安装和运行

### 前置要求

- Flutter SDK (>=3.0.0)
- Dart SDK
- 开发环境（Android Studio / VS Code / Xcode等）

### 安装步骤

1. 克隆项目
```bash
git clone <repository-url>
cd Snake
```

2. 安装依赖
```bash
flutter pub get
```

3. 运行项目
```bash
# 运行在默认设备
flutter run

# 运行在特定平台
flutter run -d chrome        # Web
flutter run -d windows       # Windows
flutter run -d macos         # macOS
flutter run -d linux         # Linux
```

## 开发指南

### 添加新游戏

1. 在 `lib/games/` 目录下创建游戏文件夹
2. 实现游戏引擎（继承Flame的Game类）
3. 创建游戏Widget（继承BaseGameWidget）
4. 在 `game_controller.dart` 中添加游戏信息
5. 在 `game_detail_screen.dart` 中添加路由

### 游戏开发示例

```dart
// 1. 创建游戏引擎
class MyGameEngine extends FlameGame {
  // 实现游戏逻辑
}

// 2. 创建游戏Widget
class MyGameWidget extends BaseGameWidget {
  @override
  Widget build(BuildContext context) {
    return GameWidget<MyGameEngine>.controlled(
      gameFactory: () => MyGameEngine(),
    );
  }
}
```

## 平台支持

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 待实现功能

- [ ] 更多游戏（俄罗斯方块、乒乓球等）
- [ ] 游戏排行榜
- [ ] 成就系统
- [ ] 游戏存档
- [ ] 在线多人游戏
- [ ] 游戏教程

## 许可证

查看 [LICENSE](LICENSE) 文件了解详情。

## 贡献

欢迎提交Issue和Pull Request！
