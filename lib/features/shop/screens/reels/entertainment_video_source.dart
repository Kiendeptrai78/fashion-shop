import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class EntertainmentVideoSource {
  static const categories = {
    'animals': 'Thú cưng', 'travel': 'Du lịch', 'nature': 'Thiên nhiên',
    'sports': 'Thể thao', 'city': 'Nhịp sống',
  };

  /// The server caches each fixed collection for 24 hours; no API key in the app.
  static Future<List<Map<String, dynamic>>> load() async {
    final today = DateTime.now();
    final page = dailySeed(today) % 3 + 1;
    // One rotating page per topic gets the first frame ready without waiting
    // for all fifteen collection pages.
    final pages = await Future.wait(categories.keys.map((category) => _loadPage(category, page)));
    return arrange(pages.expand((page) => page).toList(), date: today);
  }

  static int dailySeed(DateTime time) {
    final day = time.toUtc().add(const Duration(hours: 7));
    return day.year * 10000 + day.month * 100 + day.day;
  }

  static bool isShortVideo(Map<String, dynamic> video) {
    final seconds = video['duration'];
    return seconds is num && seconds > 0 && seconds <= 30;
  }

  static List<Map<String, dynamic>> arrange(List<Map<String, dynamic>> videos,
      {Random? random, DateTime? date}) {
    final seen = <String>{};
    final unique = videos.where((video) => isShortVideo(video) &&
        seen.add(video['url'].toString())).toList();
    unique.shuffle(random ?? Random(dailySeed(date ?? DateTime.now())));
    // Stable within a day, different next day; genuine sound stays prioritized.
    return [
      ...unique.where((video) => video['audiblePreview'] == true),
      ...unique.where((video) => video['audiblePreview'] != true),
    ];
  }

  static Future<List<Map<String, dynamic>>> _loadPage(String category, int page) async {
      try {
        final response = await http.get(Uri.https(
          'velora-video-api.velora-cloud-push.workers.dev', '/collections/$category',
          {'page': '$page'},
        ), headers: {'User-Agent': 'VELORA/1.0'}).timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) return <Map<String, dynamic>>[];
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return (data['videos'] as List).map((entry) => {
          ...Map<String, dynamic>.from(entry), 'category': category,
        }).toList();
      } catch (_) { return <Map<String, dynamic>>[]; }
  }
}
