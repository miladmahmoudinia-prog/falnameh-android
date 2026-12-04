import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AppStateProvider extends ChangeNotifier {
  static const String _profileKey = 'falneshan_user_profile_v1';
  static const String _themeKey = 'falneshan_dark_mode_v1';
  static const String _savedFortunesKey = 'falneshan_saved_fortunes_v1';

  UserProfile? _profile;
  bool _isDarkMode = true; // پیش‌فرض تم شب پرستاره لاکچری
  bool _isInitialized = false;
  List<SavedFortuneItem> _savedFortunes = [];

  UserProfile? get profile => _profile;
  bool get hasProfile => _profile != null;
  bool get isDarkMode => _isDarkMode;
  bool get isInitialized => _isInitialized;
  List<SavedFortuneItem> get savedFortunes => List.unmodifiable(_savedFortunes);

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? true;

    final profileRaw = prefs.getString(_profileKey);
    if (profileRaw != null && profileRaw.isNotEmpty) {
      try {
        _profile = UserProfile.fromJson(jsonDecode(profileRaw));
      } catch (_) {
        _profile = null;
      }
    }

    final savedRaw = prefs.getStringList(_savedFortunesKey) ?? [];
    _savedFortunes = savedRaw
        .map((e) {
          try {
            return SavedFortuneItem.fromJson(jsonDecode(e));
          } catch (_) {
            return null;
          }
        })
        .whereType<SavedFortuneItem>()
        .toList();

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile newProfile) async {
    _profile = newProfile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(newProfile.toJson()));
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    notifyListeners();
  }

  bool isFortuneSaved(String id) {
    return _savedFortunes.any((item) => item.id == id);
  }

  Future<void> toggleSaveFortune(SavedFortuneItem item) async {
    final index = _savedFortunes.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      _savedFortunes.removeAt(index);
    } else {
      _savedFortunes.insert(0, item);
      if (_savedFortunes.length > 50) {
        _savedFortunes = _savedFortunes.sublist(0, 50);
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedFortunesKey,
      _savedFortunes.map((e) => jsonEncode(e.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> removeSavedFortune(String id) async {
    _savedFortunes.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedFortunesKey,
      _savedFortunes.map((e) => jsonEncode(e.toJson())).toList(),
    );
    notifyListeners();
  }
}
