import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class RecordingEntry {
  final File file;
  final String name;
  final DateTime modified;
  final int bytes;

  const RecordingEntry({
    required this.file,
    required this.name,
    required this.modified,
    required this.bytes,
  });

  String get ext {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(dot + 1).toUpperCase() : 'AUDIO';
  }

  String get sizeLabel {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).round()} KB';
  }
}

/// Canlı radyo HTTP akışını (MP3 veya AAC/OGG) yeniden kodlamadan, orijinal
/// kalitesinde uygulama klasörü altındaki `recording` dizinine kaydeder.
class StreamRecorder {
  HttpClient? _client;
  IOSink? _sink;
  StreamSubscription<List<int>>? _sub;
  File? _currentFile;

  bool _isRecording = false;
  DateTime? _startedAt;
  int _bytesWritten = 0;
  String _detectedFormat = '';
  String _detectedBitrate = '';

  bool get isRecording => _isRecording;
  int get bytesWritten => _bytesWritten;
  String get detectedFormat => _detectedFormat;
  String get detectedBitrate => _detectedBitrate;

  Duration get elapsed =>
      _startedAt == null ? Duration.zero : DateTime.now().difference(_startedAt!);

  Future<Directory> getRecordingDir() async {
    Directory? base;
    if (Platform.isAndroid) {
      try {
        base = await getExternalStorageDirectory();
      } catch (_) {}
    }
    base ??= await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/recording');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _extensionFromContentType(String? ct) {
    final lower = (ct ?? '').toLowerCase();
    if (lower.contains('aac') || lower.contains('mp4')) return 'aac';
    if (lower.contains('ogg') || lower.contains('opus')) return 'ogg';
    if (lower.contains('mpeg') || lower.contains('mp3')) return 'mp3';
    return 'mp3';
  }

  Future<void> start({
    required String url,
    required void Function() onUpdate,
    required void Function(String error) onError,
  }) async {
    if (_isRecording) return;
    _isRecording = true;
    _bytesWritten = 0;
    _startedAt = DateTime.now();
    _detectedFormat = '';
    _detectedBitrate = '';
    onUpdate();

    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 15);
      _client = client;

      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('User-Agent', 'TurkiyePolisRadyosu/1.0 (Android; Flutter)');
      // ICY metadata kapalı: dosyaya metin baytları karışmadan temiz ses kaydedilir
      req.headers.set('Icy-MetaData', '0');

      final res = await req.close();
      if (!_isRecording) {
        client.close(force: true);
        return;
      }

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('Sunucu yanıtı: ${res.statusCode}');
      }

      final ct = res.headers.value(HttpHeaders.contentTypeHeader);
      final br = res.headers.value('icy-br') ?? '';
      final ext = _extensionFromContentType(ct);
      _detectedFormat = ext.toUpperCase();
      _detectedBitrate = br.isNotEmpty ? '$br kbps' : '';

      final dir = await getRecordingDir();
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final fileName =
          'PolisRadyosu_${now.year}-${two(now.month)}-${two(now.day)}_${two(now.hour)}-${two(now.minute)}-${two(now.second)}.$ext';
      final file = File('${dir.path}/$fileName');
      _currentFile = file;
      _sink = file.openWrite();

      _sub = res.listen(
        (chunk) {
          if (!_isRecording) return;
          _sink?.add(chunk);
          _bytesWritten += chunk.length;
        },
        onError: (_) {
          if (_isRecording) {
            stop();
            onError('Yayın akışı kesildiği için kayıt durduruldu.');
          }
        },
        onDone: () {
          if (_isRecording) {
            stop();
            onUpdate();
          }
        },
        cancelOnError: true,
      );
      onUpdate();
    } catch (_) {
      await _cleanup(deleteIfEmpty: true);
      onError('Kayıt başlatılamadı. İnternet bağlantınızı kontrol edin.');
    }
  }

  Future<File?> stop() async {
    final saved = _currentFile;
    await _cleanup(deleteIfEmpty: true);
    if (saved != null && await saved.exists() && await saved.length() > 0) {
      return saved;
    }
    return null;
  }

  Future<void> _cleanup({bool deleteIfEmpty = false}) async {
    _isRecording = false;
    _startedAt = null;
    try {
      await _sub?.cancel();
    } catch (_) {}
    _sub = null;

    try {
      await _sink?.flush();
      await _sink?.close();
    } catch (_) {}
    _sink = null;

    try {
      _client?.close(force: true);
    } catch (_) {}
    _client = null;

    if (deleteIfEmpty && _currentFile != null) {
      try {
        if (await _currentFile!.exists() && await _currentFile!.length() == 0) {
          await _currentFile!.delete();
        }
      } catch (_) {}
    }
    _currentFile = null;
  }

  Future<List<RecordingEntry>> listRecordings() async {
    final dir = await getRecordingDir();
    final entries = <RecordingEntry>[];
    if (!await dir.exists()) return entries;

    await for (final entity in dir.list()) {
      if (entity is File) {
        final stat = await entity.stat();
        if (stat.size <= 0) continue;
        final name = entity.path.split(Platform.pathSeparator).last;
        entries.add(RecordingEntry(
          file: entity,
          name: name,
          modified: stat.modified,
          bytes: stat.size,
        ));
      }
    }
    entries.sort((a, b) => b.modified.compareTo(a.modified));
    return entries;
  }

  Future<void> deleteRecording(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _cleanup(deleteIfEmpty: true);
  }
}
