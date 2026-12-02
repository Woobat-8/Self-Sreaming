class MediaUrls {
  const MediaUrls({
    required this.stream,
    required this.download,
    this.thumbnail,
  });

  final String stream;
  final String download;
  final String? thumbnail;

  factory MediaUrls.fromJson(Map<String, dynamic> json) {
    return MediaUrls(
      stream: json['stream'] as String,
      download: json['download'] as String,
      thumbnail: json['thumbnail'] as String?,
    );
  }
}

class MediaItem {
  const MediaItem({
    required this.id,
    required this.filename,
    required this.type,
    required this.mimeType,
    required this.sizeBytes,
    this.durationSeconds,
    this.width,
    this.height,
    this.urls,
  });

  final String id;
  final String filename;
  final String type;
  final String mimeType;
  final int sizeBytes;
  final double? durationSeconds;
  final int? width;
  final int? height;
  final MediaUrls? urls;

  bool get isVideo => type == 'video';
  bool get isImage => type == 'image';

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final urlsJson = json['urls'];
    return MediaItem(
      id: json['id'] as String,
      filename: json['filename'] as String,
      type: json['type'] as String,
      mimeType: json['mime_type'] as String,
      sizeBytes: json['size_bytes'] as int,
      durationSeconds: (json['duration_seconds'] as num?)?.toDouble(),
      width: json['width'] as int?,
      height: json['height'] as int?,
      urls: urlsJson is Map<String, dynamic> ? MediaUrls.fromJson(urlsJson) : null,
    );
  }

  MediaItem copyWith({MediaUrls? urls}) {
    return MediaItem(
      id: id,
      filename: filename,
      type: type,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      durationSeconds: durationSeconds,
      width: width,
      height: height,
      urls: urls ?? this.urls,
    );
  }
}

class LibraryPage {
  const LibraryPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<MediaItem> items;
  final int page;
  final int pageSize;
  final int total;

  factory LibraryPage.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? const [];
    return LibraryPage(
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(MediaItem.fromJson)
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['page_size'] as int? ?? raw.length,
      total: json['total'] as int? ?? raw.length,
    );
  }
}

enum DownloadStatus { queued, downloading, completed, failed, canceled }

class DownloadRecord {
  DownloadRecord({
    required this.item,
    required this.status,
    this.localPath,
    this.receivedBytes = 0,
    this.error,
  });

  MediaItem item;
  DownloadStatus status;
  String? localPath;
  int receivedBytes;
  String? error;

  bool get isComplete => status == DownloadStatus.completed && localPath != null;
}
