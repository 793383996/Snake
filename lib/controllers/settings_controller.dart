import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  final SharedPreferences _prefs;
  
  final Rx<ThemeMode> _themeMode = ThemeMode.system.obs;
  final RxBool _soundEnabled = true.obs;
  final RxBool _musicEnabled = true.obs;
  final RxDouble _soundVolume = 1.0.obs;
  final RxDouble _musicVolume = 0.7.obs;
  
  SettingsController(this._prefs);
  
  ThemeMode get themeMode => _themeMode.value;
  bool get soundEnabled => _soundEnabled.value;
  bool get musicEnabled => _musicEnabled.value;
  double get soundVolume => _soundVolume.value;
  double get musicVolume => _musicVolume.value;
  
  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }
  
  void _loadSettings() {
    _themeMode.value = ThemeMode.values[_prefs.getInt('theme_mode') ?? 0];
    _soundEnabled.value = _prefs.getBool('sound_enabled') ?? true;
    _musicEnabled.value = _prefs.getBool('music_enabled') ?? true;
    _soundVolume.value = _prefs.getDouble('sound_volume') ?? 1.0;
    _musicVolume.value = _prefs.getDouble('music_volume') ?? 0.7;
  }
  
  void setThemeMode(ThemeMode mode) {
    _themeMode.value = mode;
    _prefs.setInt('theme_mode', mode.index);
    Get.changeThemeMode(mode);
  }
  
  void setSoundEnabled(bool enabled) {
    _soundEnabled.value = enabled;
    _prefs.setBool('sound_enabled', enabled);
  }
  
  void setMusicEnabled(bool enabled) {
    _musicEnabled.value = enabled;
    _prefs.setBool('music_enabled', enabled);
  }
  
  void setSoundVolume(double volume) {
    _soundVolume.value = volume.clamp(0.0, 1.0);
    _prefs.setDouble('sound_volume', _soundVolume.value);
  }
  
  void setMusicVolume(double volume) {
    _musicVolume.value = volume.clamp(0.0, 1.0);
    _prefs.setDouble('music_volume', _musicVolume.value);
  }
}

