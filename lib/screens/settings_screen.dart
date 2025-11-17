import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 主题设置
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette),
                  title: const Text('主题模式'),
                  subtitle: Obx(() => Text(_getThemeModeText(settingsController.themeMode))),
                ),
                Obx(() => RadioListTile<ThemeMode>(
                  title: const Text('跟随系统'),
                  value: ThemeMode.system,
                  groupValue: settingsController.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsController.setThemeMode(value);
                    }
                  },
                )),
                Obx(() => RadioListTile<ThemeMode>(
                  title: const Text('浅色模式'),
                  value: ThemeMode.light,
                  groupValue: settingsController.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsController.setThemeMode(value);
                    }
                  },
                )),
                Obx(() => RadioListTile<ThemeMode>(
                  title: const Text('深色模式'),
                  value: ThemeMode.dark,
                  groupValue: settingsController.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsController.setThemeMode(value);
                    }
                  },
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // 音频设置
          Card(
            child: Column(
              children: [
                Obx(() => SwitchListTile(
                  secondary: const Icon(Icons.volume_up),
                  title: const Text('音效'),
                  subtitle: const Text('开启游戏音效'),
                  value: settingsController.soundEnabled,
                  onChanged: (value) {
                    settingsController.setSoundEnabled(value);
                  },
                )),
                Obx(() => settingsController.soundEnabled
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Slider(
                        value: settingsController.soundVolume,
                        onChanged: (value) {
                          settingsController.setSoundVolume(value);
                        },
                        label: '${(settingsController.soundVolume * 100).toInt()}%',
                      ),
                    )
                  : const SizedBox.shrink()),
                Obx(() => SwitchListTile(
                  secondary: const Icon(Icons.music_note),
                  title: const Text('背景音乐'),
                  subtitle: const Text('开启背景音乐'),
                  value: settingsController.musicEnabled,
                  onChanged: (value) {
                    settingsController.setMusicEnabled(value);
                  },
                )),
                Obx(() => settingsController.musicEnabled
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Slider(
                        value: settingsController.musicVolume,
                        onChanged: (value) {
                          settingsController.setMusicVolume(value);
                        },
                        label: '${(settingsController.musicVolume * 100).toInt()}%',
                      ),
                    )
                  : const SizedBox.shrink()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // 关于
          Card(
            child: ListTile(
              leading: const Icon(Icons.info),
              title: const Text('关于'),
              subtitle: const Text('游戏合集 v1.0.0'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: '游戏合集',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(Icons.games, size: 48),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }
}

