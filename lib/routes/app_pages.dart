import 'package:get/get.dart';
import '../screens/home_screen.dart';
import '../screens/game_list_screen.dart';
import '../screens/game_detail_screen.dart';
import '../screens/settings_screen.dart';

class AppPages {
  static const INITIAL = Routes.HOME;
  
  static final routes = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomeScreen(),
    ),
    GetPage(
      name: Routes.GAMES,
      page: () => const GameListScreen(),
    ),
    GetPage(
      name: Routes.GAME_DETAIL,
      page: () {
        final gameId = Get.parameters['id'] ?? '';
        return GameDetailScreen(gameId: gameId);
      },
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => const SettingsScreen(),
    ),
  ];
}

abstract class Routes {
  static const HOME = '/';
  static const GAMES = '/games';
  static const GAME_DETAIL = '/game/:id';
  static const SETTINGS = '/settings';
}

