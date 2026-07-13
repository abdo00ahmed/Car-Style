import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class ThemeCubit extends Cubit<bool> {
  ThemeCubit(bool initial) : super(initial);

  static const _prefKey = 'is_light_theme';

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_prefKey) ?? false;
    AppThemeDark.isLight = value;
    print('ThemeCubit: loaded isLight=$value from prefs');
    emit(value);
  }

  Future<void> toggle() async {
    final newVal = !state;
    AppThemeDark.isLight = newVal;
    print('ThemeCubit: toggled isLight=$newVal');
    emit(newVal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, newVal);
  }

  Future<void> setLight(bool val) async {
    AppThemeDark.isLight = val;
    print('ThemeCubit: setLight isLight=$val');
    emit(val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, val);
  }
}
