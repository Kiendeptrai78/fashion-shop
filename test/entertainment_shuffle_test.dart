import 'dart:math';
import 'package:fashion_business_app/features/shop/screens/reels/entertainment_video_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feed changes order across sessions, deduplicates and prioritizes native audio', () {
    final videos = [for (var i = 0; i < 30; i++)
      <String, dynamic>{'url': 'https://example.com/$i.mp4', 'duration': 20,
        'hasAudio': true, 'audiblePreview': i < 10}];
    final a = EntertainmentVideoSource.arrange([...videos, videos.first], random: Random(1));
    final b = EntertainmentVideoSource.arrange(videos, random: Random(2));
    expect(a.length, 30);
    expect(a.take(10).every((video) => video['audiblePreview'] == true), isTrue);
    expect(a.map((video) => video['url']).toList(),
        isNot(equals(b.map((video) => video['url']).toList())));
    expect(videos.first['url'], 'https://example.com/0.mp4');
  });

  test('daily feed stays stable within a Vietnam day and rotates the next day', () {
    final videos = [for (var i = 0; i < 40; i++)
      <String, dynamic>{'url': 'https://example.com/$i.mp4', 'duration': 15}];
    List<dynamic> order(DateTime date) => EntertainmentVideoSource.arrange(videos, date: date)
        .map((video) => video['url']).toList();
    final morning = DateTime.utc(2026, 11, 29, 18); // 01:00 Vietnam, Nov 30.
    final evening = DateTime.utc(2026, 11, 30, 16);
    final nextDay = DateTime.utc(2026, 11, 30, 17);
    expect(order(morning), order(evening));
    expect(order(morning), isNot(equals(order(nextDay))));
  });

  test('long and unverified durations cannot reach the short feed', () {
    final input = [for (final seconds in [0, 12, 30, 30.1, 600])
      <String, dynamic>{'url': 'https://example.com/$seconds.mp4', 'duration': seconds}];
    final result = EntertainmentVideoSource.arrange(input);
    expect(result.map((video) => video['duration']), unorderedEquals([12, 30]));
    expect(EntertainmentVideoSource.isShortVideo({'url': 'unknown.mp4'}), isFalse);
  });
}
