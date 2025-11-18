import 'package:get/get.dart';
import '../screens/home_screen.dart';
import '../screens/game_list_screen.dart';
import '../screens/game_detail_screen.dart';
import '../screens/settings_screen.dart';

class AppPages {
  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
    ),
    GetPage(
      name: Routes.games,
      page: () => const GameListScreen(),
    ),
    GetPage(
      name: Routes.gameDetail,
      page: () {
        final gameId = Get.parameters['id'] ?? '';
        return GameDetailScreen(gameId: gameId);
      },
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}

abstract class Routes {
  static const home = '/';
  static const games = '/games';
  static const gameDetail = '/game/:id';
  static const settings = '/settings';
}
