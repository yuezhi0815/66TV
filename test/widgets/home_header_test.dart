/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/widgets/home_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../mocks.mocks.dart';

void main() {
  testWidgets("HomeHeader renders clock and date at 720p logical", (tester) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.window.physicalSizeTestValue = const Size(1920, 1080);
    binding.window.devicePixelRatioTestValue = 1.5;

    final settingsService = MockSettingsService();
    when(settingsService.timeFormat).thenReturn(SettingsService.defaultTimeFormat);
    when(settingsService.dateFormat).thenReturn(SettingsService.defaultDateFormat);
    when(settingsService.useFahrenheit).thenReturn(false);
    final wallpaperService = MockWallpaperService();
    final weatherService = MockWeatherService();
    when(weatherService.weatherData).thenReturn(null);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsService>.value(value: settingsService),
          ChangeNotifierProvider<WallpaperService>.value(value: wallpaperService),
          ChangeNotifierProvider<WeatherService>.value(value: weatherService),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 403, child: HomeHeader()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // The clock renders as one plain text (no per-character animation), so at
    // any minute it contains the ":" separator.
    expect(find.textContaining(":"), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

