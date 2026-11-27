import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _prefKey = 'selected_language_code';

  LocaleCubit(Locale initialLocale) : super(initialLocale);

  static Future<Locale> getInitialLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey) ?? 'en';
    return Locale(savedCode);
  }

  Future<void> changeLanguage(String languageCode) async {
    if (state.languageCode == languageCode) return;
    final newLocale = Locale(languageCode);
    emit(newLocale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, languageCode);
  }

  Future<void> toggleLanguage() async {
    final newCode = state.languageCode == 'ar' ? 'en' : 'ar';
    await changeLanguage(newCode);
  }
}
