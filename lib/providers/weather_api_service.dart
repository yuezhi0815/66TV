import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_service.dart';

/// A single day of forecast. [code] is a WMO-ish weather code, see
/// [weatherCodeText]/[weatherCodeIcon].
class DayForecast {
  final DateTime date;
  final int code;
  final double maxTemp;
  final double minTemp;

  DayForecast({required this.date, required this.code, required this.maxTemp, required this.minTemp});
}

/// Current conditions snapshot.
class WeatherNow {
  final double temp;
  final int code;
  final double? maxTemp;
  final double? minTemp;
  final int? aqi;

  WeatherNow({
    required this.temp,
    required this.code,
    this.maxTemp,
    this.minTemp,
    this.aqi,
  });
}

/// Weather service with China-reachable sources, no API key:
/// primary wttr.in (works from the box), fallback Open-Meteo forecast.
/// Air quality from Open-Meteo's separate endpoint (reachable where the
/// main API host is blocked).
class WeatherApiService extends ChangeNotifier {
  final SettingsService _settings;
  final SharedPreferences _prefs;

  static const _latKey = 'weather_api_lat';
  static const _lonKey = 'weather_api_lon';
  static const _refreshInterval = Duration(minutes: 30);

  Timer? _timer;
  double? _lat;
  double? _lon;
  bool _loading = false;

  WeatherNow? _now;
  List<DayForecast> _daily = [];
  bool _failed = false;

  WeatherNow? get now => _now;
  List<DayForecast> get daily => _daily;
  bool get failed => _failed;
  bool get loading => _loading;

  WeatherApiService(this._settings, this._prefs) {
    _lat = _prefs.getDouble(_latKey);
    _lon = _prefs.getDouble(_lonKey);
    _timer = Timer.periodic(_refreshInterval, (_) => refresh());
    _startup();
  }

  Future<void> _startup() async {
    final current = _settings.weatherCity;
    if (!_settings.weatherCityManuallySet) {
      // IP 检测可能耗时十几秒，与首次天气刷新并行，不阻塞界面出数据。
      unawaited(_detectAndApplyCity(current));
    }
    await refresh();
  }

  Future<void> _detectAndApplyCity(String current) async {
    String? city;
    try {
      city = await detectCityByIp();
    } catch (e) {
      print('[WX] IP 定位失败: $e');
    }
    print('[WX] IP 定位城市: $city (当前 $current)');
    if (city != null && city != current) {
      await _settings.setWeatherCity(city, markManual: false);
      await onCityChanged();
    } else if (_isUnusableCity(current)) {
      // 旧版本可能把"未知"写进了配置，自愈回默认城市。
      await _settings.setWeatherCity('北京', markManual: false);
      await onCityChanged();
    }
  }

  Future<String?> detectCityByIp() async {
    // 1) sohu: var returnCitySN = {"cip":"...","cname":"北京市"};
    try {
      final client = HttpClient();
      try {
        final req = await client
            .getUrl(Uri.parse('https://pv.sohu.com/cityjson?ie=utf-8'))
            .timeout(const Duration(seconds: 10));
        final res = await req.close().timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final body = await res.transform(utf8.decoder).join();
          final m = RegExp(r'"cname"\s*:\s*"([^"]+)"').firstMatch(body);
          if (m != null) {
            final city = _usableCity(_normalizeCity(m.group(1)!));
            if (city != null) return city;
          }
        }
      } finally {
        client.close();
      }
    } catch (_) {}
    // 2) useragentinfo: {"data":{"province":"北京市","city":"北京市",...}}
    try {
      final json = await _getJson('https://ip.useragentinfo.com/json');
      final data = json['data'];
      if (data is Map<String, dynamic>) {
        final city = _usableCity(_normalizeCity((data['city'] ?? '') as String));
        if (city != null) return city;
        final pro = _usableCity(_normalizeCity((data['province'] ?? '') as String));
        if (pro != null) return pro;
      }
    } catch (_) {}
    // 3) ip-api: {"status":"success","regionName":"北京市","city":"北京"}
    try {
      final json = await _getJson('http://ip-api.com/json/?lang=zh-CN');
      if (json['status'] == 'success') {
        final city = _usableCity(_normalizeCity((json['city'] ?? '') as String));
        if (city != null) return city;
        final pro = _usableCity(_normalizeCity((json['regionName'] ?? '') as String));
        if (pro != null) return pro;
      }
    } catch (_) {}
    return null;
  }

  static bool _isUnusableCity(String s) => _usableCity(s) == null;

  /// 过滤掉无法用于天气查询的归属地结果。
  static String? _usableCity(String s) {
    if (s.isEmpty) return null;
    const bad = ['未知', '本机', '局域网', '内网', '保留', '私有'];
    for (final b in bad) {
      if (s.contains(b)) return null;
    }
    return s;
  }

  /// "北京市"->"北京", "河北省"->"河北", "内蒙古自治区"->"内蒙古"...
  static String _normalizeCity(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return '';
    for (final suf in ['特别行政区', '维吾尔自治区', '壮族自治区', '回族自治区', '自治区', '省', '市']) {
      if (s.endsWith(suf) && s.length > suf.length) {
        s = s.substring(0, s.length - suf.length);
        break;
      }
    }
    return s;
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    try {
      try {
        await _refreshWttr();
      } catch (e) {
        print('[WX] wttr.in 失败，转 Open-Meteo: $e');
        await _refreshOpenMeteo();
      }
      _failed = false;
      try {
        await _refreshAqi();
      } catch (e) {
        print('[WX] AQI 失败: $e'); // AQI 失败不阻断天气
      }
    } catch (e, s) {
      _failed = true;
      developer.log('WeatherApiService refresh failed', error: e, stackTrace: s);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------- wttr.in 主源

  Future<void> _refreshWttr() async {
    final city = _settings.weatherCity;
    if (_isUnusableCity(city)) throw StateError('城市不可用: $city');
    final json = await _getJson(
      'https://wttr.in/${Uri.encodeQueryComponent(city)}?format=j1&lang=zh',
    );
    final cc = (json['current_condition'] as List?)?.firstOrNull;
    final weather = (json['weather'] as List?) ?? [];
    if (cc is! Map<String, dynamic> || weather.isEmpty) {
      throw StateError('wttr.in 响应结构异常');
    }

    // 坐标（供 AQI 用）：优先 nearest_area，其次 open-meteo 地理编码。
    final area = (json['nearest_area'] as List?)?.firstOrNull;
    if (area is Map<String, dynamic>) {
      final lat = double.tryParse('${area['latitude'] ?? ''}');
      final lon = double.tryParse('${area['longitude'] ?? ''}');
      if (lat != null && lon != null) {
        _lat = lat;
        _lon = lon;
        await _prefs.setDouble(_latKey, lat);
        await _prefs.setDouble(_lonKey, lon);
      }
    }

    final days = <DayForecast>[];
    for (var i = 0; i < weather.length && i < 7; i++) {
      final w = weather[i];
      if (w is! Map<String, dynamic>) continue;
      // 用中午那条 hourly 代表当天天气。
      final hourly = (w['hourly'] as List?) ?? [];
      final noon = hourly.isEmpty ? null : hourly[hourly.length ~/ 2];
      days.add(DayForecast(
        date: DateTime.tryParse('${w['date']}') ?? DateTime.now().add(Duration(days: i)),
        code: _wwoToWmo((noon is Map<String, dynamic> ? '${noon['weatherCode']}' : '')),
        maxTemp: double.tryParse('${w['maxtempC']}') ?? 0,
        minTemp: double.tryParse('${w['mintempC']}') ?? 0,
      ));
    }
    if (days.isEmpty) throw StateError('wttr.in 预报为空');
    _daily = days;
    _now = WeatherNow(
      temp: double.tryParse('${cc['temp_C']}') ?? 0,
      code: _wwoToWmo('${cc['weatherCode']}'),
      maxTemp: _daily.first.maxTemp,
      minTemp: _daily.first.minTemp,
      aqi: _now?.aqi,
    );
  }

  /// wttr.in / WWO 天气代码 → WMO 风格代码，复用现有文案/图标映射。
  static int _wwoToWmo(String c) {
    switch (c) {
      case '113': return 0; // 晴
      case '116': return 1; // 局部多云
      case '119': return 2; // 多云
      case '122': return 3; // 阴
      case '143': case '248': case '260': case '149': return 45; // 薄雾/雾/霾/烟霾
      case '176': case '293': return 80; // 零星阵雨
      case '263': case '266': case '281': case '284': return 51; // 毛毛雨
      case '296': return 61; // 小雨
      case '299': case '305': case '353': case '356': return 81; // 阵雨
      case '302': return 63; // 中雨
      case '308': case '359': return 82; // 强降雨
      case '200': case '386': case '389': case '392': case '395': return 95; // 雷暴
      case '179': case '323': case '326': case '368': return 71; // 零星小雪
      case '227': case '329': case '332': return 73; // 雪
      case '230': case '335': case '338': case '371': case '374': case '377': return 75; // 暴雪级
      case '182': case '185': case '467': return 66; // 雨夹雪
      default: return 2;
    }
  }

  // ---------------------------------------------------------------- Open-Meteo 兜底

  Future<void> _refreshOpenMeteo() async {
    if (_lat == null || _lon == null) {
      final city = _settings.weatherCity;
      if (_isUnusableCity(city)) throw StateError('城市不可用: $city');
      await _geocode(city);
    }
    final json = await _getJson(
      'https://api.open-meteo.com/v1/forecast?latitude=$_lat&longitude=$_lon'
      '&current=temperature_2m,weather_code'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&forecast_days=7&timezone=Asia%2FShanghai',
    );
    final current = json['current'] as Map<String, dynamic>?;
    final daily = json['daily'] as Map<String, dynamic>?;
    if (current == null || daily == null) throw StateError('响应结构异常');

    final times = (daily['time'] as List?) ?? [];
    final codes = (daily['weather_code'] as List?) ?? [];
    final maxTemps = (daily['temperature_2m_max'] as List?) ?? [];
    final minTemps = (daily['temperature_2m_min'] as List?) ?? [];
    _daily = [
      for (var i = 0; i < times.length && i < codes.length && i < maxTemps.length && i < minTemps.length; i++)
        DayForecast(
          date: DateTime.tryParse('${times[i]}') ?? DateTime.now().add(Duration(days: i)),
          code: (codes[i] as num?)?.toInt() ?? 2,
          maxTemp: (maxTemps[i] as num?)?.toDouble() ?? 0,
          minTemp: (minTemps[i] as num?)?.toDouble() ?? 0,
        ),
    ];
    if (_daily.isEmpty) throw StateError('预报为空');
    _now = WeatherNow(
      temp: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      code: (current['weather_code'] as num?)?.toInt() ?? 2,
      maxTemp: _daily.first.maxTemp,
      minTemp: _daily.first.minTemp,
      aqi: _now?.aqi,
    );
  }

  Future<void> _refreshAqi() async {
    if (_lat == null || _lon == null) return;
    final json = await _getJson(
      'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$_lat&longitude=$_lon&current=us_aqi',
    );
    final aqi = ((json['current'] as Map<String, dynamic>?)?['us_aqi']) as num?;
    if (aqi != null && _now != null) {
      _now = WeatherNow(
        temp: _now!.temp,
        code: _now!.code,
        maxTemp: _now!.maxTemp,
        minTemp: _now!.minTemp,
        aqi: aqi.toInt(),
      );
    }
  }

  Future<void> _geocode(String city) async {
    final json = await _getJson(
      'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeQueryComponent(city)}&count=1&language=zh&format=json',
    );
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) throw StateError('未找到城市: $city');
    final first = results.first as Map<String, dynamic>;
    _lat = (first['latitude'] as num).toDouble();
    _lon = (first['longitude'] as num).toDouble();
    await _prefs.setDouble(_latKey, _lat!);
    await _prefs.setDouble(_lonKey, _lon!);
  }

  Future<void> onCityChanged() async {
    await _prefs.remove(_latKey);
    await _prefs.remove(_lonKey);
    _lat = null;
    _lon = null;
    await refresh();
  }

  // ---------------------------------------------------------------- HTTP

  Future<String> _getBody(String url, {String? referer}) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (referer != null) request.headers.set(HttpHeaders.refererHeader, referer);
      final response = await request.close().timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }
      return await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 15));
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> _getJson(String url, {String? referer}) async {
    final body = await _getBody(url, referer: referer);
    return jsonDecode(body) as Map<String, dynamic>;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

extension _FirstOrNullX<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

String weatherCodeText(AppLocalizations l10n, int code) {
  if (code == 0) return l10n.weatherClear;
  if (code == 1 || code == 2) return l10n.weatherPartlyCloudy;
  if (code == 3) return l10n.weatherOvercast;
  if (code == 45 || code == 48) return l10n.weatherFog;
  if (code >= 51 && code <= 55) return l10n.weatherDrizzle;
  if (code == 56 || code == 57) return l10n.weatherFreezingDrizzle;
  if (code == 61) return l10n.weatherLightRain;
  if (code == 63) return l10n.weatherRain;
  if (code == 65) return l10n.weatherHeavyRain;
  if (code == 66 || code == 67) return l10n.weatherFreezingRain;
  if (code == 71) return l10n.weatherLightSnow;
  if (code == 73) return l10n.weatherSnow;
  if (code == 75 || code == 77) return l10n.weatherHeavySnow;
  if (code == 80 || code == 81) return l10n.weatherRainShowers;
  if (code == 82) return l10n.weatherHeavyRainShowers;
  if (code == 85 || code == 86) return l10n.weatherSnowShowers;
  if (code == 95) return l10n.weatherThunderstorm;
  if (code == 96 || code == 99) return l10n.weatherThunderstormHail;
  return l10n.weatherDefault;
}

String weatherCodeIcon(int code) {
  if (code == 0) return '☀';
  if (code == 1 || code == 2) return '⛅';
  if (code == 3) return '☁';
  if (code == 45 || code == 48) return '🌫';
  if ((code >= 51 && code <= 57) || code == 61 || code == 63 || code == 80 || code == 81) return '🌧';
  if (code == 65 || code == 82) return '⛈';
  if (code == 95 || code == 96 || code == 99) return '⛈';
  if (code == 66 || code == 67) return '🌧';
  if (code == 71 || code == 73 || code == 85) return '🌨';
  if (code == 75 || code == 77 || code == 86) return '❄';
  return '⛅';
}

String aqiCategory(AppLocalizations l10n, int aqi) {
  if (aqi <= 50) return l10n.aqiGood;
  if (aqi <= 100) return l10n.aqiModerate;
  if (aqi <= 150) return l10n.aqiUnhealthyForSensitive;
  if (aqi <= 200) return l10n.aqiUnhealthy;
  if (aqi <= 300) return l10n.aqiVeryUnhealthy;
  return l10n.aqiHazardous;
}

int aqiColor(int aqi) {
  if (aqi <= 50) return 0xFF66BB6A;
  if (aqi <= 100) return 0xFF9CCC65;
  if (aqi <= 150) return 0xFFFFEE58;
  if (aqi <= 200) return 0xFFFFA726;
  if (aqi <= 300) return 0xFFEF5350;
  return 0xFF8E24AA;
}
