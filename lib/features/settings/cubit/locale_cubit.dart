import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('ar'));

  static const _key = 'locale_lang';

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_key) ?? 'ar';
    emit(Locale(lang));
  }

  Future<void> toggleLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final newLang = state.languageCode == 'ar' ? 'en' : 'ar';
    await prefs.setString(_key, newLang);
    emit(Locale(newLang));
  }
}
