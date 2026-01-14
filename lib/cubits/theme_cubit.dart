import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState(themeMode: ThemeMode.system));

  // Toggle between light and dark explicitly
  void toggleTheme() {
    if (state.themeMode == ThemeMode.light) {
      emit(const ThemeState(themeMode: ThemeMode.dark));
    } else if (state.themeMode == ThemeMode.dark) {
      emit(const ThemeState(themeMode: ThemeMode.light));
    } else {
      // If system, default to dark
      emit(const ThemeState(themeMode: ThemeMode.dark));
    }
  }

  // Set explicit theme
  void setTheme(ThemeMode mode) {
    emit(ThemeState(themeMode: mode));
  }
}

class ThemeState {
  final ThemeMode themeMode;

  const ThemeState({required this.themeMode});

  ThemeMode get effectiveThemeMode {
    switch (themeMode) {
      case ThemeMode.dark:
        return ThemeMode.dark;
      case ThemeMode.light:
        return ThemeMode.light;
      case ThemeMode.system:
      return ThemeMode.system;
    }
  }

  bool get isDark => effectiveThemeMode == ThemeMode.dark;
}
