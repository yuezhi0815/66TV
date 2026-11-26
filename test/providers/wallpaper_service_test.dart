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

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/settings_service.dart' show WALLPAPER_SOURCE_FOLDER, WALLPAPER_SOURCE_URL;
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mockito/mockito.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../mocks.mocks.dart';

void main() {
  late final _MockPathProviderPlatform pathProviderPlatform;
  late final Directory tempDir;
  late Directory currentTestDir;
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = Directory.systemTemp.createTempSync("wallpaper_service_test");
    pathProviderPlatform = _MockPathProviderPlatform();
    when(pathProviderPlatform.getApplicationDocumentsPath()).thenAnswer((_) => Future.value(tempDir.path));
    PathProviderPlatform.instance = pathProviderPlatform;
  });

  setUp(() {
    currentTestDir = tempDir.createTempSync("case");
    when(pathProviderPlatform.getApplicationDocumentsPath())
        .thenAnswer((_) => Future.value(currentTestDir.path));
  });

  tearDown(() {
    currentTestDir.deleteSync(recursive: true);
  });

  tearDownAll(() {
    tempDir.deleteSync(recursive: true);
  });

  group("pickWallpaper", () {
    test("picks image", () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final pickedFile = _MockXFile();
      when(pickedFile.readAsBytes()).thenAnswer((_) => Future.value(Uint8List.fromList([0x01])));
      final imagePicker = _MockImagePicker();
      final fLauncherChannel = MockFLauncherChannel();
      final settingsService = MockSettingsService();
      when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
      when(settingsService.autoUpdateWallpaper).thenReturn(false);
      when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
      when(imagePicker.pickImage(source: ImageSource.gallery)).thenAnswer((_) => Future.value(pickedFile));
      when(fLauncherChannel.checkForGetContentAvailability()).thenAnswer((_) => Future.value(true));
      final wallpaperService = WallpaperService(fLauncherChannel, settingsService);
      await untilCalled(pathProviderPlatform.getApplicationDocumentsPath());

      await wallpaperService.pickWallpaper();

      //verify(imagePicker.pickImage(source: ImageSource.gallery));
      // MissingPluginException(No implementation found for method pickImage on channel plugins.flutter.io/image_picker)
      //
      expect(wallpaperService.wallpaper.hashCode, 1);
    }, skip: true);

    test("throws error when no file explorer installed", () async {
      final fLauncherChannel = MockFLauncherChannel();
      when(fLauncherChannel.checkForGetContentAvailability()).thenAnswer((_) => Future.value(false));
      final settingsService = MockSettingsService();
      when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
      when(settingsService.autoUpdateWallpaper).thenReturn(false);
      when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
      final wallpaperService = WallpaperService(fLauncherChannel, settingsService);
      await untilCalled(pathProviderPlatform.getApplicationDocumentsPath());

      expect(() async => await wallpaperService.pickWallpaper(), throwsA(isInstanceOf<NoFileExplorerException>()));
    });
  });


  test("setGradient", () async {
    final fLauncherChannel = MockFLauncherChannel();
    final settingsService = MockSettingsService();
    when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
    when(settingsService.autoUpdateWallpaper).thenReturn(false);
    when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
    final wallpaperService = WallpaperService(fLauncherChannel, settingsService);

    await untilCalled(pathProviderPlatform.getApplicationDocumentsPath());
    await wallpaperService.setGradient(FLauncherGradients.greatWhale);

    verify(settingsService.setGradientUuid(FLauncherGradients.greatWhale.uuid));
    expect(wallpaperService.wallpaper, null);
  });

  group("getGradient", () {
    test("without uuid from settings", () async {
      final fLauncherChannel = MockFLauncherChannel();
      final settingsService = MockSettingsService();
      when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
      when(settingsService.autoUpdateWallpaper).thenReturn(false);
      when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
      final wallpaperService = WallpaperService(fLauncherChannel, settingsService);
      when(settingsService.gradientUuid).thenReturn(null);

      await untilCalled(pathProviderPlatform.getApplicationDocumentsPath());
      final gradient = wallpaperService.gradient;

      expect(gradient.uuid, FLauncherGradients.pitchBlack.uuid);
    });

    test("with uuid from settings", () async {
      final fLauncherChannel = MockFLauncherChannel();
      final settingsService = MockSettingsService();
      when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
      when(settingsService.autoUpdateWallpaper).thenReturn(false);
      when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
      final wallpaperService = WallpaperService(fLauncherChannel, settingsService);
      when(settingsService.gradientUuid).thenReturn(FLauncherGradients.grassShampoo.uuid);
      await untilCalled(pathProviderPlatform.getApplicationDocumentsPath());

      final gradient = wallpaperService.gradient;

      expect(gradient.uuid, FLauncherGradients.grassShampoo.uuid);
    });
  });

  group("remote wallpaper auto-update", () {
    test("fetchRemoteWallpaper downloads image and applies it as wallpaper", () async {
      final fakeClient = _FakeHttpClient(bodyBytes: [0xFF, 0xD8, 0xFF, 0xE0]);
      late WallpaperService wallpaperService;

      await HttpOverrides.runZoned(() async {
        final fLauncherChannel = MockFLauncherChannel();
        final settingsService = MockSettingsService();
        when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
        when(settingsService.autoUpdateWallpaper).thenReturn(false);
        when(settingsService.wallpaperSourceType).thenReturn(WALLPAPER_SOURCE_URL);
        when(settingsService.wallpaperUrl).thenReturn('');
        when(settingsService.wallpaperFolderPath).thenReturn('');
        when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
        wallpaperService = WallpaperService(fLauncherChannel, settingsService);
        await _waitForInitialized(wallpaperService);

        await wallpaperService.fetchRemoteWallpaper();
        wallpaperService.dispose();
      }, createHttpClient: (_) => fakeClient);

      expect(fakeClient.requestedUri.toString(),
          WallpaperService.remoteWallpaperUrl);
      expect(fakeClient.idHeader,
          base64Encode(utf8.encode(WallpaperService.remoteWallpaperId)));
      expect(wallpaperService.wallpaper, isNotNull);
    });

    test("fetchRemoteWallpaper keeps current wallpaper when server returns error",
        () async {
      final fakeClient = _FakeHttpClient(bodyBytes: [0xFF, 0xD8], statusCode: 404);
      late WallpaperService wallpaperService;

      await HttpOverrides.runZoned(() async {
        final fLauncherChannel = MockFLauncherChannel();
        final settingsService = MockSettingsService();
        when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
        when(settingsService.autoUpdateWallpaper).thenReturn(false);
        when(settingsService.wallpaperSourceType).thenReturn(WALLPAPER_SOURCE_URL);
        when(settingsService.wallpaperUrl).thenReturn('');
        when(settingsService.wallpaperFolderPath).thenReturn('');
        when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
        wallpaperService = WallpaperService(fLauncherChannel, settingsService);
        await _waitForInitialized(wallpaperService);

        await wallpaperService.fetchRemoteWallpaper();
        wallpaperService.dispose();
      }, createHttpClient: (_) => fakeClient);

      expect(wallpaperService.wallpaper, isNull);
    });

    test("fetches wallpaper automatically on init when auto-update is enabled",
        () async {
      final fakeClient = _FakeHttpClient(bodyBytes: [0xFF, 0xD8, 0xFF, 0xE0]);
      late WallpaperService wallpaperService;

      await HttpOverrides.runZoned(() async {
        final fLauncherChannel = MockFLauncherChannel();
        final settingsService = MockSettingsService();
        when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
        when(settingsService.autoUpdateWallpaper).thenReturn(true);
        when(settingsService.wallpaperSourceType).thenReturn(WALLPAPER_SOURCE_URL);
        when(settingsService.wallpaperUrl).thenReturn('');
        when(settingsService.wallpaperFolderPath).thenReturn('');
        when(settingsService.wallpaperUpdateIntervalMinutes).thenReturn(5);
        wallpaperService = WallpaperService(fLauncherChannel, settingsService);

        await _waitForInitialized(wallpaperService);
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (wallpaperService.wallpaper == null &&
            DateTime.now().isBefore(deadline)) {
          await Future.delayed(const Duration(milliseconds: 10));
        }
        wallpaperService.dispose();
      }, createHttpClient: (_) => fakeClient);

      expect(wallpaperService.wallpaper, isNotNull);
    });
  });
}

Future<void> _waitForInitialized(WallpaperService service) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!service.isInitialized && DateTime.now().isBefore(deadline)) {
    await Future.delayed(const Duration(milliseconds: 5));
  }
  expect(service.isInitialized, isTrue);
}

class _MockImagePicker extends Mock implements ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) =>
      super.noSuchMethod(
          Invocation.method(#pickImage, [], {
            #source: source,
            #maxWidth: maxWidth,
            #maxHeight: maxHeight,
            #imageQuality: imageQuality,
            #preferredCameraDevice: preferredCameraDevice,
            #requestFullMetadata: requestFullMetadata,
          }),
          returnValue: Future<XFile?>.value());
}

// ignore: must_be_immutable
class _MockXFile extends Mock implements XFile {
  @override
  Future<Uint8List> readAsBytes() => super
      .noSuchMethod(Invocation.method(#readAsBytes, []), returnValue: Future<Uint8List>.value(Uint8List.fromList([])));
}

class _MockPathProviderPlatform extends Mock with MockPlatformInterfaceMixin implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() =>
      super.noSuchMethod(Invocation.method(#getApplicationDocumentsPath, []), returnValue: Future<String?>.value());
}

class _FakeHttpClient implements HttpClient {
  final List<int> bodyBytes;
  int statusCode;
  Uri? requestedUri;
  String? idHeader;

  _FakeHttpClient({this.bodyBytes = const [], this.statusCode = 200});

  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requestedUri = url;
    return _FakeHttpClientRequest(this);
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  final _FakeHttpClient client;
  @override
  final HttpHeaders headers;

  _FakeHttpClientRequest(this.client) : headers = _FakeHttpHeaders(client);

  @override
  Future<HttpClientResponse> close() async =>
      _FakeHttpResponse(client.bodyBytes, client.statusCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpResponse extends Stream<List<int>> implements HttpClientResponse {
  final List<int> bytes;
  @override
  final int statusCode;
  @override
  final HttpHeaders headers = _FakeHttpHeaders(null);

  _FakeHttpResponse(this.bytes, this.statusCode);

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      Stream<List<int>>.value(bytes).listen(
        onData,
        onError: onError,
        onDone: onDone,
        cancelOnError: cancelOnError,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  final _FakeHttpClient? client;

  @override
  ContentType? contentType = ContentType('image', 'jpeg');

  _FakeHttpHeaders(this.client);

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    if (client != null && name.toLowerCase() == 'id') {
      client!.idHeader = value.toString();
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
