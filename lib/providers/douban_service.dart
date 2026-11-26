import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 豆瓣热播影视数据（2026-11-22）。
///
/// 数据源：m.douban.com rexxar API + 网页详情（movie.douban.com 的移动端接口）。
/// 列表各取 10 条；详情异步补齐并缓存到 SharedPreferences，接口失效时
/// 首页仍可用上次缓存渲染，不阻塞启动。
class DoubanMedia {
  final String id;
  final String kind; // 'movie' | 'tv'
  final String title;
  final String posterUrl;
  final double? rating;
  final int ratingCount;
  final String subtitle;
  final String detailUrl;
  final String? year;
  final String? originalTitle;
  final String? aka;
  final String? genres;
  final String? directors;
  final String? writers;
  final String? actors;
  final String? regions;
  final String? languages;
  final String? releaseDate;
  final String? durations;
  final String? imdb;
  final String? episodesInfo;
  final String? nullRatingReason;
  final String? intro;
  /// 1~5 星占比，索引 0=1 星。来自 /rating 接口。
  final List<double>? ratingStats;
  /// 好于同类百分比，例如 [("剧情片", 0.93), ("爱情片", 0.96)]。
  final List<Map<String, dynamic>>? typeRanks;
  final int wishCount;
  final int doneCount;
  /// 详情富化是否已成功（2026-11-23 新增）：
  /// 旧逻辑只补「缺简介/缺海报」的条目，feed 自带简介+海报的条目
  /// （如 青春共体）永不进富化队列，导演/主演/地区 等字段恒为「—」。
  /// 现改为全量富化一次并打标，持久化避免每小时刷新重复打接口。
  final bool enriched;

  const DoubanMedia({
    required this.id,
    required this.kind,
    required this.title,
    required this.posterUrl,
    required this.rating,
    required this.ratingCount,
    required this.subtitle,
    required this.detailUrl,
    this.year,
    this.originalTitle,
    this.aka,
    this.genres,
    this.directors,
    this.writers,
    this.actors,
    this.regions,
    this.languages,
    this.releaseDate,
    this.durations,
    this.imdb,
    this.episodesInfo,
    this.nullRatingReason,
    this.intro,
    this.ratingStats,
    this.typeRanks,
    this.wishCount = 0,
    this.doneCount = 0,
    this.enriched = false,
  });

  String get displayRating => rating == null || rating! <= 0 ? '暂无' : rating!.toStringAsFixed(1);

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'title': title,
        'posterUrl': posterUrl,
        'rating': rating,
        'ratingCount': ratingCount,
        'subtitle': subtitle,
        'detailUrl': detailUrl,
        'year': year,
        'originalTitle': originalTitle,
        'aka': aka,
        'genres': genres,
        'directors': directors,
        'writers': writers,
        'actors': actors,
        'regions': regions,
        'languages': languages,
        'releaseDate': releaseDate,
        'durations': durations,
        'imdb': imdb,
        'episodesInfo': episodesInfo,
        'nullRatingReason': nullRatingReason,
        'intro': intro,
        'ratingStats': ratingStats,
        'typeRanks': typeRanks,
        'wishCount': wishCount,
        'doneCount': doneCount,
        'enriched': enriched,
      };

  factory DoubanMedia.fromJson(Map<String, dynamic> json) => DoubanMedia(
        id: json['id'] as String? ?? '',
        kind: json['kind'] as String? ?? 'movie',
        title: json['title'] as String? ?? '',
        posterUrl: json['posterUrl'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble(),
        ratingCount: json['ratingCount'] as int? ?? 0,
        subtitle: json['subtitle'] as String? ?? '',
        detailUrl: json['detailUrl'] as String? ?? '',
        year: json['year'] as String?,
        originalTitle: json['originalTitle'] as String?,
        aka: json['aka'] as String?,
        genres: json['genres'] as String?,
        directors: json['directors'] as String?,
        writers: json['writers'] as String?,
        actors: json['actors'] as String?,
        regions: json['regions'] as String?,
        languages: json['languages'] as String?,
        releaseDate: json['releaseDate'] as String?,
        durations: json['durations'] as String?,
        imdb: json['imdb'] as String?,
        episodesInfo: json['episodesInfo'] as String?,
        nullRatingReason: json['nullRatingReason'] as String?,
        intro: json['intro'] as String?,
        ratingStats: (json['ratingStats'] as List?)?.map((e) => (e as num).toDouble()).toList(),
        typeRanks: (json['typeRanks'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        wishCount: json['wishCount'] as int? ?? 0,
        doneCount: json['doneCount'] as int? ?? 0,
        enriched: json['enriched'] as bool? ?? false,
      );

  DoubanMedia copyWithDetail(Map<String, dynamic> d, String descHtml, Map<String, dynamic> ratingData) => DoubanMedia(
        id: id,
        kind: kind,
        title: title,
        // 2026-11-23 用户指正：feed 无海报的条目详情页海报恒缺失。
        // 详情接口 pic/cover 兜底补海报（large > normal > cover.url）。
        posterUrl: _picFromDetail(d) ?? posterUrl,
        rating: _num(d['rating'] is Map ? d['rating']['value'] : d['rating']) ?? rating,
        ratingCount: _int(d['rating'] is Map ? d['rating']['count'] : null) ?? ratingCount,
        subtitle: subtitle,
        detailUrl: detailUrl,
        year: _str(d['year']) ?? year,
        writers: _descValue(descHtml, '编剧') ?? writers,
        releaseDate: _descValue(descHtml, '上映') ?? _join(d['pubdate']) ?? releaseDate,
        durations: _descValue(descHtml, '片长') ?? _join(d['durations']) ?? durations,
        regions: _join(d['countries']) ?? _descValue(descHtml, '地区') ?? regions,
        languages: _join(d['languages']) ?? _descValue(descHtml, '语言') ?? languages,
        genres: _join(d['genres']) ?? _descValue(descHtml, '类型') ?? genres,
        directors: _names(d['directors']) ?? _descValue(descHtml, '导演') ?? directors,
        actors: _names(d['actors']) ?? _descValue(descHtml, '主演') ?? actors,
        aka: _join(d['aka']) ?? _descValue(descHtml, '又名') ?? aka,
        originalTitle: _str(d['original_title']) ?? _descValue(descHtml, '原名') ?? originalTitle,
        imdb: _descValue(descHtml, 'IMDb') ?? imdb,
        episodesInfo: _str(d['episodes_info']) ?? episodesInfo,
        nullRatingReason: _str(d['null_rating_reason']) ?? nullRatingReason,
        intro: _str(d['intro']) ?? intro,
        ratingStats: (ratingData['stats'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? ratingStats,
        typeRanks: (ratingData['type_ranks'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? typeRanks,
        wishCount: _int(ratingData['wish_count']) ?? wishCount,
        doneCount: _int(ratingData['done_count']) ?? doneCount,
        enriched: true,
      );

  /// 从详情接口 JSON 提取海报图：pic.large > pic.normal > cover.url。
  static String? _picFromDetail(Map<String, dynamic> d) {
    final pic = d['pic'];
    if (pic is Map) {
      for (final k in const ['large', 'normal']) {
        final v = pic[k]?.toString() ?? '';
        if (v.isNotEmpty) return v;
      }
    }
    final cover = d['cover'];
    if (cover is Map) {
      final v = cover['url']?.toString() ?? '';
      if (v.isNotEmpty) return v;
    }
    return null;
  }

  /// 解析豆瓣 h5 影片信息表：<tr><td>标签</td><td>值</td></tr>。
  /// 编剧 / IMDb / 多地上映日期只在网页版给出，rexxar 详情接口没有。
  static String? _descValue(String html, String label) {
    if (html.isEmpty) return null;
    final rows = RegExp(r'<tr>\s*<td>(.*?)</td>\s*<td>(.*?)</td>\s*</tr>', dotAll: true).allMatches(html);
    for (final m in rows) {
      final k = _cleanHtml(m.group(1));
      if (k != label) continue;
      final v = _cleanHtml(m.group(2));
      return v.isEmpty ? null : v;
    }
    return null;
  }

  static String _cleanHtml(String? s) {
    if (s == null) return '';
    var v = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' / ');
    v = v.replaceAll(RegExp(r'<[^>]+>'), '');
    v = v
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return v.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static double? _num(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');
  static int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');
  static String? _str(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  static String? _join(dynamic v) {
    if (v is List) {
      final s = v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(' / ');
      return s.isEmpty ? null : s;
    }
    return _str(v);
  }

  static String? _names(dynamic v) {
    if (v is List) {
      final s = v
          .map((e) => e is Map ? e['name']?.toString() ?? '' : e.toString())
          .where((e) => e.trim().isNotEmpty)
          .join(' / ');
      return s.isEmpty ? null : s;
    }
    return _str(v);
  }
}

class DoubanService extends ChangeNotifier {
  static const _cacheKey = 'douban_hot_media_v2';
  static const _ua = 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36';
  static const _referer = 'https://m.douban.com/';
  static const _collections = {
    'movie': 'movie_hot_gaia',
    'tv': 'tv_hot',
  };

  final SharedPreferences _prefs;
  List<DoubanMedia> _movies = const [];
  List<DoubanMedia> _tvShows = const [];
  bool _loading = false;
  DateTime? _lastUpdated;
  /// 每小时后台刷新定时器（2026-11-23 用户要求：除开机更新外每小时更新）。
  /// 2026-11-24 用户要求：设置里关闭【热播推荐】显示时，取消数据更新任务。
  Timer? _hourlyTimer;
  bool _enabled = false;

  DoubanService(this._prefs) {
    _restore();
  }

  /// 由外部在设置变化时调用。enabled=false 时停掉定时器、不再发起任何抓取。
  void setEnabled(bool enabled) {
    if (_enabled == enabled) return;
    _enabled = enabled;
    if (enabled) {
      unawaited(refresh());
      _hourlyTimer?.cancel();
      _hourlyTimer = Timer.periodic(const Duration(hours: 1), (_) {
        print('[Douban] hourly background refresh');
        unawaited(refresh());
      });
    } else {
      _hourlyTimer?.cancel();
      _hourlyTimer = null;
    }
  }

  @override
  void dispose() {
    _hourlyTimer?.cancel();
    super.dispose();
  }

  List<DoubanMedia> get movies => _movies;
  List<DoubanMedia> get tvShows => _tvShows;
  bool get loading => _loading;
  DateTime? get lastUpdated => _lastUpdated;
  bool get hasData => _movies.isNotEmpty || _tvShows.isNotEmpty;

  Map<String, String> get _headers => const {
        'User-Agent': _ua,
        'Referer': _referer,
        'Accept': 'application/json, text/plain, */*',
        'Accept-Language': 'zh-CN,zh;q=0.9',
      };

  Future<void> refresh() async {
    // 2026-11-24 用户要求：关闭显示时取消数据更新。
    if (!_enabled) return;
    if (_loading) return;
    _loading = true;
    notifyListeners();
    // 两个列表独立抓取：一条失败不拖累另一条。顺序执行：实测豆瓣对同 IP
    // 并发请求限流，同时发两个列表第二个会被拒（盒上电影行在、电视剧行丢）。
    var movies = await _fetchCollection('movie');
    var tvShows = await _fetchCollection('tv');
    for (var i = 0; i < 2 && movies.isEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 900));
      movies = await _fetchCollection('movie');
    }
    for (var i = 0; i < 2 && tvShows.isEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 900));
      tvShows = await _fetchCollection('tv');
    }
    // 抓取失败（限流/断网）时保留缓存旧数据，不清空已有行。
    if (movies.isNotEmpty) _movies = movies;
    if (tvShows.isNotEmpty) _tvShows = tvShows;
    _lastUpdated = DateTime.now();
    await _persist();
    _loading = false;
    notifyListeners();
    // 详情异步补齐（失败静默，列表字段已足够渲染首页卡片）。
    unawaited(_enrichDetails());
  }

  Future<List<DoubanMedia>> _fetchCollection(String kind) async {
    final name = _collections[kind]!;
    final uri = Uri.parse('https://m.douban.com/rexxar/api/v2/subject_collection/$name/items'
        '?start=0&count=10&items_only=1');
    try {
      final resp = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 12));
      // debugPrint 在 release 下被裁，用 developer.log 保证设备侧可见。
      if (resp.statusCode != 200) {
        print('[Douban] $name HTTP ${resp.statusCode}');
        return const [];
      }
      final body = json.decode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final items = (body['subject_collection_items'] as List? ?? const []).take(10);
      final parsed = items.map((raw) => _parseItem(raw as Map<String, dynamic>, kind)).where((m) => m.id.isNotEmpty).toList();
      print('[Douban] $name OK n=${parsed.length}');
      return parsed;
    } catch (e) {
      print('[Douban] $name fetch failed: $e');
      return const [];
    }
  }

  DoubanMedia _parseItem(Map<String, dynamic> x, String kind) {
    final rating = x['rating'] is Map ? x['rating'] as Map : const {};
    final cover = x['cover'] is Map ? (x['cover']['url'] ?? '').toString() : '';
    final pic = x['pic'] is Map ? x['pic'] as Map : const {};
    final poster = cover.isNotEmpty ? cover : (pic['normal'] ?? pic['large'] ?? '').toString();
    final subtitle = (x['card_subtitle'] ?? x['info'] ?? '').toString();
    return DoubanMedia(
      id: (x['id'] ?? '').toString(),
      kind: kind,
      title: (x['title'] ?? '').toString(),
      posterUrl: poster,
      rating: DoubanMedia._num(rating['value']),
      ratingCount: DoubanMedia._int(rating['count']) ?? 0,
      subtitle: subtitle,
      detailUrl: 'https://movie.douban.com/subject/${x['id']}/',
      year: DoubanMedia._str(x['year']),
      genres: kind == 'tv' ? DoubanMedia._join(x['tags']) : null,
      intro: DoubanMedia._str(x['comment']) ?? DoubanMedia._str(x['description']),
    );
  }

  Future<void> _enrichDetails() async {
    final all = [..._movies, ..._tvShows];
    // 限并发 3，避免 20 条详情同时打接口触发风控。
    // 2026-11-23 用户指正：feed 自带简介+海报的条目（青春共体）旧条件进不了
    // 队列，详情字段恒「—」。改为：未成功富化过的全量补，enriched 标记持久化。
    final queue = Queue<DoubanMedia>()..addAll(all.where((m) => !m.enriched));
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final m = queue.removeFirst();
        try {
          final prefix = m.kind == 'tv' ? 'tv' : 'movie';
          final detailUri = Uri.parse('https://m.douban.com/rexxar/api/v2/$prefix/${m.id}?ck=&for_mobile=1');
          final ratingUri = Uri.parse('https://m.douban.com/rexxar/api/v2/$prefix/${m.id}/rating');
          final descUri = Uri.parse('https://www.douban.com/doubanapp//h5/movie/${m.id}/desc');
          final responses = await Future.wait([
            http.get(detailUri, headers: _headers).timeout(const Duration(seconds: 12)),
            http.get(ratingUri, headers: _headers).timeout(const Duration(seconds: 12)),
            http.get(descUri, headers: _headers).timeout(const Duration(seconds: 12)),
          ]);
          final d = responses[0].statusCode == 200
              ? json.decode(utf8.decode(responses[0].bodyBytes)) as Map<String, dynamic>
              : <String, dynamic>{};
          final r = responses[1].statusCode == 200
              ? json.decode(utf8.decode(responses[1].bodyBytes)) as Map<String, dynamic>
              : <String, dynamic>{};
          final desc = responses[2].statusCode == 200 ? utf8.decode(responses[2].bodyBytes) : '';
          if (responses[0].statusCode != 200) {
            debugPrint('[Douban] detail ${m.kind}/${m.id} HTTP ${responses[0].statusCode}');
          }
          if (d.isNotEmpty) _replaceWithDetail(m.id, m.copyWithDetail(d, desc, r));
        } catch (e) {
          debugPrint('[Douban] detail ${m.kind}/${m.id} failed: $e');
        }
      }
    }
    await Future.wait([worker(), worker(), worker()]);
    await _persist();
    notifyListeners();
  }

  void _replaceWithDetail(String id, DoubanMedia updated) {
    _movies = _movies.map((m) => m.id == id ? updated : m).toList();
    _tvShows = _tvShows.map((m) => m.id == id ? updated : m).toList();
  }

  Future<void> _persist() async {
    await _prefs.setString(_cacheKey, json.encode({
      'updatedAt': _lastUpdated?.toIso8601String(),
      'movies': _movies.map((e) => e.toJson()).toList(),
      'tvShows': _tvShows.map((e) => e.toJson()).toList(),
    }));
  }

  void _restore() {
    try {
      final raw = _prefs.getString(_cacheKey);
      if (raw == null) return;
      final d = json.decode(raw) as Map<String, dynamic>;
      _movies = ((d['movies'] as List?) ?? const []).map((e) => DoubanMedia.fromJson(e as Map<String, dynamic>)).toList();
      _tvShows = ((d['tvShows'] as List?) ?? const []).map((e) => DoubanMedia.fromJson(e as Map<String, dynamic>)).toList();
      _lastUpdated = DateTime.tryParse(d['updatedAt']?.toString() ?? '');
    } catch (_) {}
  }
}

class HttpException implements Exception {
  final String message;
  final Uri? uri;
  HttpException(this.message, {this.uri});
  @override
  String toString() => 'HttpException: $message';
}
