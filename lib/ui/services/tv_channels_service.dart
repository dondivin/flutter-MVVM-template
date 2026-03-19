import 'dart:convert';

import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/model/tv_channel_model.dart';
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/http_service.dart';
import 'package:template_project/ui/services/logger_service.dart';

class TvChannelsService {
  HttpService get _http => locator<HttpService>();

  String? get _baseUrl {
    final url = EnvironmentService.config.baseApiUrl;
    if (url.isEmpty || url == 'https://dev-api.example.com') return null;
    return url;
  }

  Future<List<TvChannelModel>> getChannels({
    String? searchQuery,
    String? category,
    String? country,
  }) async {
    if (_baseUrl == null || _baseUrl!.isEmpty) {
      return _filterChannels(_builtInChannels, searchQuery: searchQuery, category: category);
    }

    try {
      final queryParams = <String, String>{};
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        queryParams['q'] = searchQuery.trim();
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (country != null && country.isNotEmpty) {
        queryParams['country'] = country;
      }
      final uri = Uri.parse('$_baseUrl/api/channels').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final response = await _http.get(uri);
      final body = jsonDecode(response.body);
      List<dynamic> list;
      if (body is List) {
        list = body;
      } else if (body is Map && body['channels'] != null) {
        list = body['channels'] as List;
      } else {
        list = [];
      }
      return list
          .map((e) => TvChannelModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TvChannelsService getChannels failed: $e',
          tag: 'TvChannels');
      return _filterChannels(_builtInChannels, searchQuery: searchQuery, category: category);
    }
  }

  /// Parse M3U/M3U8 playlist content into channel models.
  List<TvChannelModel> parseM3u(String content) {
    final channels = <TvChannelModel>[];
    final lines = content.split('\n');
    String? currentName;
    String? currentLogo;
    String? currentGroup;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.startsWith('#EXTINF:')) {
        final nameMatch = RegExp(r',(.+)$').firstMatch(line);
        currentName = nameMatch?.group(1)?.trim() ?? 'Unknown';
        final logoMatch =
            RegExp(r'tvg-logo="([^"]*)"').firstMatch(line);
        currentLogo = logoMatch?.group(1);
        final groupMatch =
            RegExp(r'group-title="([^"]*)"').firstMatch(line);
        currentGroup = groupMatch?.group(1);
      } else if (line.isNotEmpty &&
          !line.startsWith('#') &&
          currentName != null) {
        channels.add(TvChannelModel.fromM3u(
          name: currentName,
          url: line,
          logo: currentLogo,
          group: currentGroup,
        ));
        currentName = null;
        currentLogo = null;
        currentGroup = null;
      }
    }
    return channels;
  }

  /// Load channels from a remote M3U playlist URL.
  Future<List<TvChannelModel>> loadFromM3uUrl(String url) async {
    try {
      final response = await _http.get(Uri.parse(url));
      return parseM3u(response.body);
    } catch (e) {
      LoggerService.warning('Failed to load M3U from $url: $e',
          tag: 'TvChannels');
      return [];
    }
  }

  List<TvChannelModel> _filterChannels(
    List<TvChannelModel> channels, {
    String? searchQuery,
    String? category,
  }) {
    var filtered = channels;
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      filtered =
          filtered.where((c) => c.name.toLowerCase().contains(q)).toList();
    }
    if (category != null && category.isNotEmpty) {
      filtered = filtered.where((c) => c.category == category).toList();
    }
    return filtered;
  }

  List<String> getCategories() {
    final cats = _builtInChannels
        .map((c) => c.category)
        .whereType<String>()
        .toSet()
        .toList();
    cats.sort();
    return cats;
  }

  // ---------------------------------------------------------------------------
  // Built-in channels with publicly available free-to-air HLS streams
  // ---------------------------------------------------------------------------
  static const _builtInChannels = [
    TvChannelModel(
      id: 'nasa',
      name: 'NASA TV',
      category: 'Science',
      streamUrl:
          'https://ntv1.akamaized.net/hls/live/2014075/NASA-NTV1-HLS/master.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e5/NASA_logo.svg/200px-NASA_logo.svg.png',
    ),
    TvChannelModel(
      id: 'dw_en',
      name: 'DW News',
      category: 'News',
      streamUrl:
          'https://dwamdstream102.akamaized.net/hls/live/2015525/dwstream102/index.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4c/Deutsche_Welle_logo.svg/200px-Deutsche_Welle_logo.svg.png',
    ),
    TvChannelModel(
      id: 'france24_en',
      name: 'France 24',
      category: 'News',
      streamUrl:
          'https://stream.france24.com/live/hls/f24_en_hi.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/07/France_24_logo.svg/200px-France_24_logo.svg.png',
    ),
    TvChannelModel(
      id: 'aljazeera',
      name: 'Al Jazeera English',
      category: 'News',
      streamUrl:
          'https://live-hls-web-aje.getaj.net/AJE/index.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/en/thumb/f/f2/Aljazeera_eng.svg/200px-Aljazeera_eng.svg.png',
    ),
    TvChannelModel(
      id: 'euronews',
      name: 'Euronews',
      category: 'News',
      streamUrl:
          'https://rakuten-euronews-1-eu.samsung.wurl.tv/playlist.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4a/Euronews_2016_logo.svg/200px-Euronews_2016_logo.svg.png',
    ),
    TvChannelModel(
      id: 'cgtn',
      name: 'CGTN',
      category: 'News',
      streamUrl:
          'https://news.cgtn.com/resource/live/english/cgtn-news.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a1/CGTN.svg/200px-CGTN.svg.png',
    ),
    TvChannelModel(
      id: 'bloomberg_eu',
      name: 'Bloomberg TV',
      category: 'Business',
      streamUrl:
          'https://www.bloomberg.com/media-manifest/streams/eu.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/56/Bloomberg_logo.svg/200px-Bloomberg_logo.svg.png',
    ),
    TvChannelModel(
      id: 'rt_doc',
      name: 'RT Documentary',
      category: 'Documentary',
      streamUrl:
          'https://rtd.rt.com/on-air/rt-doc-hd/playlist.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a0/RT_logo.svg/200px-RT_logo.svg.png',
    ),
    TvChannelModel(
      id: 'nhk_world',
      name: 'NHK World',
      category: 'News',
      streamUrl:
          'https://nhkworld.webcdn.stream.ne.jp/www11/nhkworld-tv/domestic/263942/live.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e4/NHK_World-Japan_Logo.svg/200px-NHK_World-Japan_Logo.svg.png',
    ),
    TvChannelModel(
      id: 'arirang',
      name: 'Arirang TV',
      category: 'Entertainment',
      streamUrl:
          'https://amdlive-ch01-ctnd-com.akamaized.net/arirang_1ch/smil:arirang_1ch.smil/playlist.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/95/Arirang_TV_logo.svg/200px-Arirang_TV_logo.svg.png',
    ),
    TvChannelModel(
      id: 'trt_world',
      name: 'TRT World',
      category: 'News',
      streamUrl:
          'https://tv-trtworld.medya.trt.com.tr/master.m3u8',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/TRT_World.png/200px-TRT_World.png',
    ),
    TvChannelModel(
      id: 'pbs_nature',
      name: 'PBS Nature',
      category: 'Documentary',
      streamUrl:
          'https://pbs.lls.cdn.path.net/pbs/stream4/hls/live.m3u8',
    ),
    TvChannelModel(
      id: 'fashion_tv',
      name: 'Fashion TV',
      category: 'Entertainment',
      streamUrl:
          'https://fash1043.cloudycdn.services/slive/_definst_/ftv_midnite_secrets/playlist.m3u8',
    ),
    TvChannelModel(
      id: 'lofi_music',
      name: 'Lofi Hip Hop Radio',
      category: 'Music',
      streamUrl:
          'https://play.streamafrica.net/lofi',
    ),
    TvChannelModel(
      id: 'classic_arts',
      name: 'Classic Arts Showcase',
      category: 'Music',
      streamUrl:
          'https://classicarts.akamaized.net/hls/live/1024257/CAS/master.m3u8',
    ),
  ];
}
