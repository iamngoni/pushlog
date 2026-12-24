import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<StorageService> storageWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return StorageService(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts on system so the phone setting is honoured', () async {
    final cubit = ThemeModeCubit(await storageWith({}));
    expect(cubit.state, ThemeMode.system);
  });

  test('restores a stored choice', () async {
    final dark = ThemeModeCubit(
      await storageWith({ThemeModeCubit.storageKey: 'dark'}),
    );
    expect(dark.state, ThemeMode.dark);

    final light = ThemeModeCubit(
      await storageWith({ThemeModeCubit.storageKey: 'light'}),
    );
    expect(light.state, ThemeMode.light);
  });

  test('falls back to system on an unreadable value', () async {
    final cubit = ThemeModeCubit(
      await storageWith({ThemeModeCubit.storageKey: 'chartreuse'}),
    );
    expect(cubit.state, ThemeMode.system);
  });

  test('a choice survives a restart, and can be given back', () async {
    final storage = await storageWith({});
    for (final mode in ThemeMode.values) {
      final cubit = ThemeModeCubit(storage);
      await cubit.set(mode);
      expect(cubit.state, mode);
      expect(ThemeModeCubit(storage).state, mode);
    }
  });
}
