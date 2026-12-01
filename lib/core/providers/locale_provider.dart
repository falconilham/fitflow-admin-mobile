import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefLocaleKey = 'app_locale_code';

class AppLocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    _restoreLocale();
    return const Locale('id', 'ID');
  }

  Future<void> _restoreLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefLocaleKey);
      if (saved == 'en') {
        state = const Locale('en', 'US');
      } else if (saved == 'id') {
        state = const Locale('id', 'ID');
      }
    } catch (_) {
      // Fall back to default Indonesian locale if storage is unavailable.
    }
  }

  Future<void> setLanguage(String languageCode) async {
    final normalized = languageCode == 'en' ? 'en' : 'id';
    state = normalized == 'en'
        ? const Locale('en', 'US')
        : const Locale('id', 'ID');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLocaleKey, normalized);
    } catch (_) {
      // Ignore persistence failures; in-memory state is already updated.
    }
  }
}

final appLocaleProvider = NotifierProvider<AppLocaleNotifier, Locale>(
  AppLocaleNotifier.new,
);
