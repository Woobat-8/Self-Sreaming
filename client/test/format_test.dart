import 'package:flutter_test/flutter_test.dart';
import 'package:household_media/data/format.dart';
import 'package:household_media/data/media_models.dart';

void main() {
  test('normalizeBaseUrl strips trailing slash', () {
    expect(normalizeBaseUrl('https://media.example.com/'), 'https://media.example.com');
  });

  test('looksLikeHttpUrl', () {
    expect(looksLikeHttpUrl('https://media.example.com'), isTrue);
    expect(looksLikeHttpUrl('not a url'), isFalse);
  });

  test('MediaItem.fromJson', () {
    final item = MediaItem.fromJson({
      'id': 'abc',
      'filename': 'clip.mp4',
      'type': 'video',
      'mime_type': 'video/mp4',
      'size_bytes': 1024,
      'duration_seconds': 12.5,
      'width': 1920,
      'height': 1080,
      'urls': {
        'stream': 'https://example/stream',
        'download': 'https://example/download',
        'thumbnail': 'https://example/thumb',
      },
    });
    expect(item.isVideo, isTrue);
    expect(item.urls?.thumbnail, 'https://example/thumb');
  });
}
