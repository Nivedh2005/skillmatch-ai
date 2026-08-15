import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends StateNotifier<String> {
  LanguageController() : super('en') {
    _restore();
  }

  static const _prefKey = 'preferred_language';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_prefKey) ?? 'en';
  }

  Future<void> setLanguage(String code) async {
    state = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
  }
}

final languageProvider = StateNotifierProvider<LanguageController, String>(
  (ref) => LanguageController(),
);
