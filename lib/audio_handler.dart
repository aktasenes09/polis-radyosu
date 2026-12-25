import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Yayın adresleri. Her kanal için sırayla denenecek yedek adresler tanımlıdır;
/// bazı cihaz / ağ kombinasyonlarında SHOUTcast'in `;` sonekli adresi
/// açılamazsa sonekli olmayan adres denenir.
const ulusalStreamUrls = [
  'https://m.egm.gov.tr:8093/;',
  'https://m.egm.gov.tr:8093/',
];
const tsmStreamUrls = [
  'https://m.egm.gov.tr:8095/;',
  'https://m.egm.gov.tr:8095/',
];

const ulusalMediaId = 'tpr_ulusal';
const tsmMediaId = 'tpr_tsm';
const radioTitle = 'Türkiye Polis Radyosu';

/// Android Auto tarama listesinde gösterilen kapak görseli
/// (başka bir süreçten okunabilmesi için android.resource adresi kullanılır).
final _autoArtUri =
    Uri.parse('android.resource://tr.gov.egm.polis_radyosu/drawable/auto_art');

MediaItem stationItem(bool tsm, {Uri? artUri, String? subtitle}) => MediaItem(
      id: tsm ? tsmMediaId : ulusalMediaId,
      title: tsm ? '$radioTitle • TSM' : radioTitle,
      artist: subtitle ?? (tsm ? 'TSM / 94.4 Ankara Radyosu' : 'Ulusal Yayın'),
      album: 'Canlı Yayın',
      artUri: artUri ?? (Platform.isAndroid ? _autoArtUri : null),
      playable: true,
      isLive: true,
    );

/// Uygulamanın tek ses oynatıcısını yöneten ve bildirim çubuğu, kilit ekranı,
/// kulaklık tuşları, Android Auto ve CarPlay ile konuşan ses işleyicisi.
///
/// Uygulama arayüzü açıkken komutlar [onPlayStation] / [onPlay] / [onStop]
/// kancaları üzerinden ana ekrandaki yeniden bağlanma mantığına yönlendirilir.
/// Arayüz yokken (ör. Android Auto veya CarPlay yayını arka planda
/// başlattığında) işleyici yayını doğrudan başlatır.
class RadioAudioHandler extends BaseAudioHandler {
  RadioAudioHandler(this.player) {
    player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: (Object e, StackTrace st) => _broadcastState(),
    );
    player.playingStream.listen((_) => _broadcastState());
    player.sequenceStateStream.listen((state) {
      final tag = state.currentSource?.tag;
      if (tag is MediaItem) mediaItem.add(tag);
    });
    _broadcastState();
  }

  final AudioPlayer player;

  /// Ana ekran açıkken komutları devralan kancalar.
  Future<void> Function(bool tsm)? onPlayStation;
  Future<void> Function()? onPlay;
  Future<void> Function()? onStop;

  /// Kullanıcı yayını dinlemek istiyorken (yeniden bağlanma sırasında dahil)
  /// true kalır. Bu sayede kısa kopmalarda ön plan servisi kapatılmaz ve
  /// Android yayını arka planda öldürmez.
  bool keepAlive = false;

  bool lastTsm = false;

  List<MediaItem> get stations => [stationItem(false), stationItem(true)];

  void _broadcastState() {
    final playing = player.playing;
    var ps = const {
      ProcessingState.idle: AudioProcessingState.idle,
      ProcessingState.loading: AudioProcessingState.loading,
      ProcessingState.buffering: AudioProcessingState.buffering,
      ProcessingState.ready: AudioProcessingState.ready,
      ProcessingState.completed: AudioProcessingState.completed,
    }[player.processingState]!;
    if (keepAlive &&
        (ps == AudioProcessingState.idle ||
            ps == AudioProcessingState.completed)) {
      ps = AudioProcessingState.loading;
    }
    final active = playing || keepAlive;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        active ? MediaControl.stop : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.playPause,
        MediaAction.playFromMediaId,
        MediaAction.playFromSearch,
        MediaAction.skipToNext,
        MediaAction.skipToPrevious,
        MediaAction.stop,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: ps,
      playing: playing || (keepAlive && ps != AudioProcessingState.idle),
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
    ));
  }

  /// Durum yayınını dışarıdan tazelemek için (ör. keepAlive değişince).
  void refreshState() => _broadcastState();

  // ---------------- Komutlar ----------------

  @override
  Future<void> play() async {
    if (onPlay != null) return onPlay!();
    await _directPlay(lastTsm);
  }

  @override
  Future<void> pause() => stop();

  @override
  Future<void> stop() async {
    if (onStop != null) return onStop!();
    keepAlive = false;
    try {
      await player.stop();
    } catch (_) {}
    _broadcastState();
  }

  @override
  Future<void> playFromMediaId(String mediaId,
      [Map<String, dynamic>? extras]) async {
    final tsm = mediaId == tsmMediaId;
    if (onPlayStation != null) return onPlayStation!(tsm);
    await _directPlay(tsm);
  }

  @override
  Future<void> playFromSearch(String query,
      [Map<String, dynamic>? extras]) async {
    final q = query.toLowerCase();
    final tsm = q.contains('tsm') || q.contains('sanat');
    return playFromMediaId(tsm ? tsmMediaId : ulusalMediaId);
  }

  @override
  Future<void> skipToNext() =>
      playFromMediaId(lastTsm ? ulusalMediaId : tsmMediaId);

  @override
  Future<void> skipToPrevious() => skipToNext();

  @override
  Future<void> onTaskRemoved() async {
    if (!player.playing && !keepAlive) await stop();
  }

  // ---------------- Android Auto tarama ağacı ----------------

  @override
  Future<List<MediaItem>> getChildren(String parentMediaId,
      [Map<String, dynamic>? options]) async {
    switch (parentMediaId) {
      case AudioService.browsableRootId:
        return stations;
      case AudioService.recentRootId:
        return [stationItem(lastTsm)];
      default:
        return const [];
    }
  }

  @override
  Future<MediaItem?> getMediaItem(String mediaId) async {
    if (mediaId == tsmMediaId) return stationItem(true);
    if (mediaId == ulusalMediaId) return stationItem(false);
    return null;
  }

  // ---------------- Arayüz yokken doğrudan oynatma ----------------

  Future<void> _directPlay(bool tsm) async {
    lastTsm = tsm;
    keepAlive = true;
    final item = stationItem(tsm);
    mediaItem.add(item);
    _broadcastState();
    final urls = tsm ? tsmStreamUrls : ulusalStreamUrls;
    for (final url in urls) {
      try {
        await player.stop();
        await player.setAudioSource(
          AudioSource.uri(Uri.parse(url), tag: item),
        );
        unawaited(player.play().catchError((_) {}));
        return;
      } catch (_) {
        // Sıradaki yedek adresi dene
      }
    }
    keepAlive = false;
    _broadcastState();
  }
}
