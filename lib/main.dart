import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'audio_handler.dart';
import 'recorder.dart';
import 'reminders.dart';
import 'schedule_data.dart';

final streamUrl = ulusalStreamUrls.first;
final tsmStreamUrl = tsmStreamUrls.first;
const radioName = radioTitle;
const whatsappUrl = 'https://wa.me/905521550006';
const instagramUrl = 'https://www.instagram.com/polisradyosutr';
const facebookUrl = 'https://www.facebook.com/polisradyosutr';
const xUrl = 'https://x.com/polisradyosutr';
const youtubeUrl = 'https://www.youtube.com/@TurkiyePolisRadyosu';
const nsosyalUrl = 'https://nsosyal.com/polisradyosutr';

const _bgChannel = MethodChannel('tr.gov.egm.polis_radyosu/background');
const _spectrumChannel = EventChannel('tr.gov.egm.polis_radyosu/spectrum');

// Tasarım renk paleti
const bgDarkTop = Color(0xFF061124);
const bgDarkMid = Color(0xFF0D2142);
const bgDarkBot = Color(0xFF071326);
const cardSurface = Color(0xFF172742);
const cardBorder = Color(0xFF364D73);
const accentCyan = Color(0xFF47C4FF);
const accentBlue = Color(0xFF4E89FF);
const accentPurple = Color(0xFF7B76FF);
const liveRed = Color(0xFFE53935);
const amberBorder = Color(0xFFE89B42);
const textMuted = Color(0xFF93ABC9);

String _trNorm(String input) => input
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .replaceAll('Ğ', 'ğ')
    .replaceAll('Ü', 'ü')
    .replaceAll('Ş', 'ş')
    .replaceAll('Ö', 'ö')
    .replaceAll('Ç', 'ç')
    .toLowerCase();

Future<void> openLink(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bağlantı açılamadı')),
    );
  }
}

class Freq {
  final String il, ilce, mhz;
  const Freq(this.il, this.ilce, this.mhz);
  String get key => '$il|$ilce';
}

Future<List<Freq>> loadFreqs() async {
  final raw = await rootBundle.loadString('assets/frekanslar.csv');
  return raw
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .map((l) {
        final p = l.trim().split(',');
        return Freq(p[0], p[1], p[2]);
      })
      .toList();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) => true;

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final player = AudioPlayer(
    userAgent: 'TurkiyePolisRadyosu/1.1 (Mobile; Flutter)',
    // ÖNEMLİ: İstek başlıkları yerel 127.0.0.1 vekil sunucusu yerine doğrudan
    // ExoPlayer / AVPlayer'a iletilir. Vekil sunucu bazı cihazlarda (ör. S23)
    // yerel düz metin (cleartext) kısıtı ve ayrı TLS sertifika deposu
    // nedeniyle yayının hiç başlamamasına yol açabiliyordu.
    useProxyForRequestHeaders: false,
    handleInterruptions: true,
    androidApplyAudioAttributes: true,
    handleAudioSessionActivation: true,
    audioLoadConfiguration: const AudioLoadConfiguration(
      androidLoadControl: AndroidLoadControl(
        minBufferDuration: Duration(seconds: 20),
        maxBufferDuration: Duration(seconds: 60),
        bufferForPlaybackDuration: Duration(milliseconds: 2500),
        bufferForPlaybackAfterRebufferDuration: Duration(seconds: 3),
        prioritizeTimeOverSizeThresholds: true,
      ),
      darwinLoadControl: DarwinLoadControl(
        preferredForwardBufferDuration: Duration(seconds: 20),
      ),
    ),
  );

  try {
    audioHandler = await AudioService.init(
      builder: () => RadioAudioHandler(player),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'tr.gov.egm.polis_radyosu.audio',
        androidNotificationChannelName: radioName,
        androidNotificationIcon: 'drawable/ic_stat_radio',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        notificationColor: Color(0xFF0D2142),
        androidBrowsableRootExtras: {
          'android.media.browse.CONTENT_STYLE_SUPPORTED': true,
          'android.media.browse.CONTENT_STYLE_PLAYABLE_HINT': 1,
          'android.media.browse.CONTENT_STYLE_BROWSABLE_HINT': 1,
        },
      ),
    ).timeout(const Duration(seconds: 6));
  } catch (_) {
    // Servis başlatılamazsa uygulama ön planda yine de çalabilsin.
    audioHandler = RadioAudioHandler(player);
  }

  // CarPlay (iOS) köprüsü: araç ekranındaki istasyon listesinden gelen komutlar
  const MethodChannel('tr.gov.egm.polis_radyosu/carplay')
      .setMethodCallHandler((call) async {
    switch (call.method) {
      case 'play':
        await audioHandler.playFromMediaId(
            call.arguments == 'tsm' ? tsmMediaId : ulusalMediaId);
        return true;
      case 'stop':
        await audioHandler.stop();
        return true;
    }
    return null;
  });

  runApp(const App());
}

late RadioAudioHandler audioHandler;

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: radioName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bgDarkTop,
          colorScheme: ColorScheme.fromSeed(
            seedColor: accentBlue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const Splash(),
      );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _scale = Tween<double>(begin: 0.72, end: 1.45).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 27,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 35,
      ),
    ]).animate(_ctrl);

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation, secondaryAnimation) => const Home(),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
        ));
      }
    });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final logoSize = (size.shortestSide * 0.44).clamp(130.0, 210.0);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          ),
          child: Image.asset(
            'assets/tpr_logo.png',
            width: logoSize,
            height: logoSize,
          ),
        ),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AudioPlayer player;
  late final AnimationController _waveCtrl;
  final ReminderService _reminders = ReminderService();
  final StreamRecorder _recorder = StreamRecorder();
  String? _playingRecPath;
  bool _isTsm = false;

  List<Freq> freqs = [];
  Set<String> favs = {};
  String? statusMessage;
  SharedPreferences? prefs;
  Uri? _artUri;

  bool _wantPlay = false;
  bool _reconnecting = false;
  bool _interrupted = false;
  bool _batteryOptimized = false;
  int _retryCount = 0;
  int _urlIndex = 0;
  double _volume = 1.0;
  double _lastNonZeroVolume = 1.0;
  int _tipIndex = 0;

  Timer? _reconnectTimer;
  Timer? _bufferingWatchdog;
  Timer? _clockTimer;
  Timer? _tipTimer;
  Timer? _recTimer;
  StreamSubscription<PlaybackEvent>? _eventSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  StreamSubscription<dynamic>? _spectrumSub;
  StreamSubscription<int?>? _sessionIdSub;
  final ValueNotifier<List<double>> _spectrumNotifier =
      ValueNotifier<List<double>>(List<double>.filled(32, 0.0));
  bool _hasRealSpectrum = false;
  int? _lastAudioSessionId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    player = audioHandler.player;
    // Bildirim, kulaklık tuşu, Android Auto ve CarPlay komutları ana ekrandaki
    // yeniden bağlanma mantığından geçsin (arayüz durumu senkron kalsın).
    audioHandler.onPlayStation = _playStationFromSystem;
    audioHandler.onPlay = () async {
      if (!_wantPlay) await _togglePlay();
    };
    audioHandler.onStop = () async {
      if (_wantPlay || player.playing) await _stopPlayback();
    };
    // Android Auto yayını arayüz açılmadan başlattıysa ekranı senkronla
    if (player.playing || audioHandler.keepAlive) {
      _wantPlay = true;
      _isTsm = audioHandler.lastTsm;
    }
    _init();
  }

  Future<void> _playStationFromSystem(bool tsm) async {
    if (_playingRecPath != null) {
      _playingRecPath = null;
    }
    if (mounted) {
      setState(() {
        _isTsm = tsm;
        statusMessage = tsm ? 'TSM Yayına bağlanıyor...' : 'Bağlanıyor...';
      });
    } else {
      _isTsm = tsm;
    }
    _wantPlay = true;
    _retryCount = 0;
    await _connectAndPlay();
  }

  Future<void> _init() async {
    prefs = await SharedPreferences.getInstance();
    favs = (prefs!.getStringList('favs') ?? []).toSet();
    _volume = (prefs!.getDouble('volume') ?? 1.0).clamp(0.0, 1.0);
    if (_volume > 0) _lastNonZeroVolume = _volume;
    await player.setVolume(_volume);
    await _reminders.init(prefs!);
    freqs = await loadFreqs();
    _artUri = await _prepareLogoUri();
    await _configureAudioSession();
    await _checkBatteryOptimization();

    if (Platform.isAndroid) {
      _spectrumSub = _spectrumChannel.receiveBroadcastStream().listen(
        (dynamic data) {
          if (data is List && data.length == 32) {
            _hasRealSpectrum = true;
            _spectrumNotifier.value =
                data.map((e) => (e as num).toDouble()).toList();
          }
        },
        onError: (_) {},
      );
      _sessionIdSub = player.androidAudioSessionIdStream.listen((sid) {
        if (sid != null && sid != 0) {
          _lastAudioSessionId = sid;
          if (_wantPlay && player.playing) {
            _startSpectrum(sid);
          }
        }
      });
    }

    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });

    _tipTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (mounted) {
        setState(() {
          _tipIndex = (_tipIndex + 1) % trafficRuleAlerts.length;
        });
      }
    });

    _eventSub = player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace st) {
        if (_wantPlay) {
          _urlIndex++;
          _scheduleReconnect(
              'Bağlantı koptu (${_shortError(e)}), yeniden bağlanılıyor...');
        }
      },
    );

    _stateSub = player.playerStateStream.listen((state) {
      if (state.playing && state.processingState == ProcessingState.ready) {
        if (!_waveCtrl.isAnimating) _waveCtrl.repeat();
        final sid = player.androidAudioSessionId ?? _lastAudioSessionId;
        if (sid != null && sid != 0) {
          _startSpectrum(sid);
        }
      } else {
        if (_waveCtrl.isAnimating) _waveCtrl.stop();
        _stopSpectrum();
      }

      if (!_wantPlay) {
        _bufferingWatchdog?.cancel();
        return;
      }

      if (state.playing && state.processingState == ProcessingState.ready) {
        _retryCount = 0;
        _reconnecting = false;
        _bufferingWatchdog?.cancel();
        if (statusMessage != null && mounted) {
          setState(() => statusMessage = null);
        }
        return;
      }

      if (state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering) {
        _startBufferingWatchdog();
        return;
      }

      if ((state.processingState == ProcessingState.completed ||
              state.processingState == ProcessingState.idle) &&
          !_reconnecting &&
          !_interrupted) {
        _urlIndex++;
        _scheduleReconnect('Yayın kesildi, yeniden bağlanılıyor...');
      }
    });

    if (mounted) setState(() {});
  }

  Future<Uri?> _prepareLogoUri() async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/tpr_logo.jpg');
      if (!await file.exists()) {
        final bytes = await rootBundle.load('assets/logo.jpg');
        await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      }
      return Uri.file(file.path);
    } catch (_) {
      return null;
    }
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin) {
          _interrupted = true;
        } else {
          final wasInterrupted = _interrupted;
          _interrupted = false;
          if (wasInterrupted && _wantPlay && !player.playing) {
            _scheduleReconnect('Yayına yeniden bağlanılıyor...');
          }
        }
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        if (_wantPlay) _stopPlayback();
      });
    } catch (_) {}
  }

  Future<void> _checkBatteryOptimization() async {
    if (!Platform.isAndroid) return;
    try {
      final ignoring = await _bgChannel
          .invokeMethod<bool>('isIgnoringBatteryOptimizations');
      if (mounted) {
        setState(() => _batteryOptimized = !(ignoring ?? true));
      }
    } catch (_) {}
  }

  Future<void> _requestBatteryExemption() async {
    if (!Platform.isAndroid) return;
    try {
      await _bgChannel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkBatteryOptimization();
      if (mounted) setState(() {});
      if (_wantPlay && !_reconnecting && !player.playing && !_interrupted) {
        _scheduleReconnect('Yayına yeniden bağlanılıyor...');
      }
    }
  }

  void _startBufferingWatchdog() {
    _bufferingWatchdog?.cancel();
    _bufferingWatchdog = Timer(const Duration(seconds: 12), () {
      if (!_wantPlay || _interrupted) return;
      final ps = player.processingState;
      if (ps == ProcessingState.buffering || ps == ProcessingState.loading) {
        _urlIndex++;
        _scheduleReconnect('Bağlantı yenileniyor...');
      }
    });
  }

  void _scheduleReconnect(String msg) {
    if (!_wantPlay) return;
    _bufferingWatchdog?.cancel();
    _reconnectTimer?.cancel();
    _reconnecting = true;
    if (mounted) setState(() => statusMessage = msg);

    final delayMs = [1500, 3000, 5000, 8000][_retryCount.clamp(0, 3)];
    _retryCount++;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_wantPlay) _connectAndPlay();
    });
  }

  Future<void> _setLocks(bool acquire) async {
    if (!Platform.isAndroid) return;
    try {
      await _bgChannel.invokeMethod(acquire ? 'acquireLocks' : 'releaseLocks');
    } catch (_) {}
  }

  List<String> get _channelUrls => _isTsm ? tsmStreamUrls : ulusalStreamUrls;
  String get _activeStreamUrl =>
      _channelUrls[_urlIndex % _channelUrls.length];

  /// Hata nedenini kullanıcıya kısa ve anlaşılır biçimde gösterir
  /// (cihaza özel sorunları teşhis etmeyi kolaylaştırır).
  String _shortError(Object e) {
    if (e is PlayerException) {
      final msg = (e.message ?? '').trim();
      return 'Kod ${e.code}${msg.isNotEmpty ? ': ${msg.length > 60 ? msg.substring(0, 60) : msg}' : ''}';
    }
    if (e is PlayerInterruptedException) return 'Kesildi';
    if (e is TimeoutException) return 'Zaman aşımı';
    final s = e.toString();
    return s.length > 60 ? s.substring(0, 60) : s;
  }

  Future<void> _connectAndPlay() async {
    if (!_wantPlay) return;
    _bufferingWatchdog?.cancel();
    _reconnectTimer?.cancel();
    _reconnecting = true;
    audioHandler.keepAlive = true;
    audioHandler.lastTsm = _isTsm;
    await _setLocks(true);
    final artistLabel = _isTsm
        ? 'TSM Yayını'
        : (getCurrentScheduleSlot()?.title ?? 'Canlı Yayın');

    Object? lastError;
    // Kanalın tüm yedek adreslerini sırayla dene
    for (var attempt = 0; attempt < _channelUrls.length; attempt++) {
      if (!_wantPlay) return;
      final url = _activeStreamUrl;
      try {
        await player.stop();
        await player
            .setAudioSource(
              AudioSource.uri(
                Uri.parse(url),
                tag: stationItem(
                  _isTsm,
                  artUri: _artUri,
                  subtitle: artistLabel,
                ),
              ),
              preload: true,
            )
            .timeout(const Duration(seconds: 15));
        if (!_wantPlay) return;
        await player.setVolume(_volume);
        _startBufferingWatchdog();
        unawaited(player.play().catchError((Object e) {
          if (_wantPlay) {
            _urlIndex++;
            _scheduleReconnect(
                'Bağlantı koptu (${_shortError(e)}), yeniden bağlanılıyor...');
          }
        }));
        return;
      } catch (e) {
        lastError = e;
        _urlIndex++; // sıradaki yedek adrese geç
      }
    }
    if (_wantPlay) {
      _scheduleReconnect(lastError == null
          ? 'Bağlantı kurulamadı, tekrar deneniyor...'
          : 'Bağlantı kurulamadı (${_shortError(lastError)}), tekrar deneniyor...');
    }
  }

  Future<void> _startSpectrum(int sessionId) async {
    if (!Platform.isAndroid) return;
    try {
      await _bgChannel.invokeMethod('startSpectrum', sessionId);
    } catch (_) {}
  }

  Future<void> _stopSpectrum() async {
    _spectrumNotifier.value = List<double>.filled(32, 0.0);
    if (!Platform.isAndroid) return;
    try {
      await _bgChannel.invokeMethod('stopSpectrum');
    } catch (_) {}
  }

  Future<void> _stopPlayback() async {
    _wantPlay = false;
    _reconnecting = false;
    _interrupted = false;
    _retryCount = 0;
    _reconnectTimer?.cancel();
    _bufferingWatchdog?.cancel();
    audioHandler.keepAlive = false;
    await _stopSpectrum();
    await _setLocks(false);
    try {
      await player.stop();
    } catch (_) {}
    audioHandler.refreshState();
    if (mounted) setState(() => statusMessage = null);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    audioHandler.onPlayStation = null;
    audioHandler.onPlay = null;
    audioHandler.onStop = null;
    _waveCtrl.dispose();
    _spectrumNotifier.dispose();
    _clockTimer?.cancel();
    _tipTimer?.cancel();
    _recTimer?.cancel();
    _reconnectTimer?.cancel();
    _bufferingWatchdog?.cancel();
    _eventSub?.cancel();
    _stateSub?.cancel();
    _interruptionSub?.cancel();
    _noisySub?.cancel();
    _spectrumSub?.cancel();
    _sessionIdSub?.cancel();
    _recorder.dispose();
    _stopSpectrum();
    if (!audioHandler.keepAlive) {
      _setLocks(false);
    }
    super.dispose();
  }

  String _formatRecDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleRecording() async {
    if (_recorder.isRecording) {
      _recTimer?.cancel();
      final saved = await _recorder.stop();
      if (mounted) setState(() {});
      if (!mounted) return;
      if (saved != null) {
        final name = saved.path.split(Platform.pathSeparator).last;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 4),
            content: Text('Kayıt tamamlandı: recording/$name'),
            action: SnackBarAction(
              label: 'Kayıtlarım',
              textColor: accentCyan,
              onPressed: _openRecordingsSheet,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kayıt kaydedilemedi (boş akış)')),
        );
      }
      return;
    }

    await _setLocks(true);
    _recTimer?.cancel();
    _recTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _recorder.isRecording) setState(() {});
    });

    await _recorder.start(
      url: _activeStreamUrl,
      onUpdate: () {
        if (mounted) setState(() {});
      },
      onError: (msg) {
        _recTimer?.cancel();
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        }
      },
    );
  }

  Future<void> _togglePlay() async {
    if (_wantPlay) {
      await _stopPlayback();
    } else {
      _wantPlay = true;
      _retryCount = 0;
      if (mounted) {
        setState(() => statusMessage =
            _isTsm ? 'TSM Yayına bağlanıyor...' : 'Bağlanıyor...');
      }
      await _connectAndPlay();
    }
  }

  Future<void> _selectChannel(bool toTsm) async {
    if (_isTsm == toTsm) return;
    setState(() {
      _isTsm = toTsm;
      if (_wantPlay) {
        statusMessage = toTsm ? 'TSM Yayına bağlanıyor...' : 'Bağlanıyor...';
      }
    });
    if (_wantPlay) {
      _retryCount = 0;
      await _connectAndPlay();
    }
  }

  Future<void> _startTsmStream() async {
    _isTsm = true;
    _wantPlay = true;
    _retryCount = 0;
    if (mounted) setState(() => statusMessage = 'TSM Yayına bağlanıyor...');
    await _connectAndPlay();
  }

  void _setVolume(double value) {
    final v = value.clamp(0.0, 1.0);
    setState(() {
      _volume = v;
      if (v > 0) _lastNonZeroVolume = v;
    });
    player.setVolume(v);
    prefs?.setDouble('volume', v);
  }

  void _toggleMute() {
    if (_volume > 0) {
      _setVolume(0);
    } else {
      _setVolume(_lastNonZeroVolume > 0 ? _lastNonZeroVolume : 0.7);
    }
  }

  void _toggleFav(Freq f) {
    setState(() => favs.contains(f.key) ? favs.remove(f.key) : favs.add(f.key));
    prefs?.setStringList('favs', favs.toList());
  }

  Future<void> _toggleReminder(ScheduleSlot slot, [StateSetter? modalSet]) async {
    if (prefs == null) return;
    final added = await _reminders.toggleReminder(slot, prefs!);
    if (mounted) setState(() {});
    modalSet?.call(() {});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            added
                ? '${dayNames[slot.weekday - 1]} ${slot.startLabel} "${slot.title}" için 30 dk önce hatırlatıcı kuruldu.'
                : '"${slot.title}" hatırlatıcısı kaldırıldı.',
          ),
        ),
      );
    }
  }

  // ---------------- POP-UP SEKMELER ----------------

  Future<void> _openFrequenciesSheet({bool initialOnlyFavs = false}) async {
    if (freqs.isEmpty) {
      freqs = await loadFreqs();
      if (mounted) setState(() {});
    }
    if (!mounted) return;
    String q = '';
    bool onlyFavs = initialOnlyFavs;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final lq = _trNorm(q.trim());
          final items = freqs.where((f) {
            if (onlyFavs && !favs.contains(f.key)) return false;
            if (lq.isEmpty) return true;
            return _trNorm('${f.il} ${f.ilce}').contains(lq) ||
                f.mhz.contains(lq);
          }).toList();

          return _GlassSheet(
            title: 'Frekanslar',
            subtitle: 'Türkiye geneli il ve ilçe FM frekansları',
            icon: Icons.radio_rounded,
            child: Column(
              children: [
                // Yakınlaştırılabilir Türkiye Frekans Haritası
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 175,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1D36),
                      border: Border.all(color: cardBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Stack(
                      children: [
                        InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: Center(
                            child: Image.asset(
                              'assets/harita_gri.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Yakınlaştırmak için iki parmakla büyüt',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          prefixIcon:
                              const Icon(Icons.search, color: accentCyan),
                          hintText: 'İl, ilçe veya frekans ara...',
                          hintStyle: const TextStyle(color: textMuted),
                          filled: true,
                          fillColor: cardSurface,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: cardBorder),
                          ),
                        ),
                        onChanged: (v) => setModal(() => q = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: onlyFavs,
                      onSelected: (v) => setModal(() => onlyFavs = v),
                      label: const Text('Favori'),
                      avatar: Icon(
                        onlyFavs ? Icons.star : Icons.star_border,
                        size: 16,
                        color: onlyFavs ? Colors.amber : textMuted,
                      ),
                      selectedColor: accentBlue.withAlpha(65),
                      backgroundColor: cardSurface,
                      side: const BorderSide(color: cardBorder),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Text(
                            onlyFavs
                                ? 'Henüz favori frekans eklenmedi'
                                : 'Sonuç bulunamadı',
                            style: const TextStyle(color: textMuted),
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: cardBorder.withAlpha(90),
                          ),
                          itemBuilder: (_, i) {
                            final f = items[i];
                            final isFav = favs.contains(f.key);
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              title: Text(
                                f.ilce == f.il ? f.il : '${f.il} / ${f.ilce}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${f.mhz} MHz FM',
                                style: const TextStyle(
                                  color: accentCyan,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  isFav ? Icons.star : Icons.star_border,
                                  color: isFav ? Colors.amber : textMuted,
                                ),
                                onPressed: () {
                                  _toggleFav(f);
                                  setModal(() {});
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openScheduleSheet({int? initialDay}) async {
    int selectedDay = initialDay ?? DateTime.now().weekday;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final slots = weeklySchedule[selectedDay] ?? const [];
          final now = DateTime.now();

          return _GlassSheet(
            title: 'Yayın Akışı',
            subtitle:
                'Gün seçin, zil ikonuna dokunarak 30 dk önce hatırlatıcı kurun',
            icon: Icons.sensors_rounded,
            child: Column(
              children: [
                // Gün seçici alt sekmeler
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, idx) {
                      final day = idx + 1;
                      final active = day == selectedDay;
                      final isToday = day == now.weekday;
                      return GestureDetector(
                        onTap: () => setModal(() => selectedDay = day),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: active
                                ? const LinearGradient(
                                    colors: [accentBlue, accentCyan],
                                  )
                                : null,
                            color: active ? null : cardSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? accentCyan
                                  : isToday
                                      ? amberBorder
                                      : cardBorder,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              dayShortNames[idx],
                              style: TextStyle(
                                color: active ? Colors.white : textMuted,
                                fontWeight: active || isToday
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: slots.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final slot = slots[i];
                      final isLiveNow = selectedDay == now.weekday &&
                          now.hour >= slot.startHour &&
                          now.hour < slot.endHour;
                      final hasRem = _reminders.isReminderSet(slot);

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: isLiveNow
                              ? accentBlue.withAlpha(45)
                              : cardSurface.withAlpha(200),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isLiveNow
                                ? accentCyan
                                : hasRem
                                    ? amberBorder.withAlpha(180)
                                    : cardBorder.withAlpha(140),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: bgDarkTop.withAlpha(180),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                slot.timeRange,
                                style: const TextStyle(
                                  color: accentCyan,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slot.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (isLiveNow)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 2),
                                      child: Text(
                                        '● Şu an yayında',
                                        style: TextStyle(
                                          color: Color(0xFFFF6B6B),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: hasRem
                                  ? 'Hatırlatıcıyı Kaldır'
                                  : '30 dk önce hatırlat',
                              onPressed: () => _toggleReminder(slot, setModal),
                              icon: Icon(
                                hasRem
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_none_rounded,
                                color: hasRem ? amberBorder : textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openProgramsSheet() async {
    final programs = getFeaturedPrograms();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => _GlassSheet(
          title: 'Programlar',
          subtitle: 'Haftalık özel programlar ve yayın saatleri',
          icon: Icons.calendar_month_rounded,
          child: ListView.separated(
            itemCount: programs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final pg = programs[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardSurface.withAlpha(210),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder.withAlpha(150)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pg.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final slot in pg.slots)
                          Builder(builder: (_) {
                            final hasRem = _reminders.isReminderSet(slot);
                            final repeatTag =
                                slot.title.contains('(TEKRAR)') ? ' • T' : '';
                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => _toggleReminder(slot, setModal),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: hasRem
                                      ? amberBorder.withAlpha(45)
                                      : bgDarkTop.withAlpha(170),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: hasRem
                                        ? amberBorder
                                        : cardBorder.withAlpha(140),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      hasRem
                                          ? Icons.notifications_active_rounded
                                          : Icons.notifications_none_rounded,
                                      size: 14,
                                      color: hasRem ? amberBorder : accentCyan,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${dayShortNames[slot.weekday - 1]} ${slot.startLabel}$repeatTag',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openRemindersSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final active = _reminders.getActiveSlotsSorted();
          final now = DateTime.now();

          return _GlassSheet(
            title: 'Hatırlatıcılarım',
            subtitle:
                'Seçtiğiniz programlar başlamadan 30 dakika önce bildirim düşer',
            icon: Icons.notifications_active_rounded,
            child: Column(
              children: [
                Expanded(
                  child: active.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.notifications_off_outlined,
                                  size: 48, color: textMuted),
                              SizedBox(height: 12),
                              Text(
                                'Henüz program hatırlatıcısı eklemediniz.',
                                style: TextStyle(color: textMuted),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Aşağıdaki butondan yayın akışına geçip istediğiniz programın zil ikonuna dokunabilirsiniz.',
                                style:
                                    TextStyle(color: textMuted, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: active.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final slot = active[i];
                            final diff = _reminders
                                .nextOccurrence(slot, now)
                                .difference(now);
                            final soon = !diff.isNegative &&
                                diff <= const Duration(minutes: 30);

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: soon
                                    ? liveRed.withAlpha(35)
                                    : cardSurface.withAlpha(210),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: soon ? liveRed : cardBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.alarm_rounded,
                                    color: soon ? liveRed : amberBorder,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          slot.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${dayNames[slot.weekday - 1]} • ${slot.timeRange}',
                                          style: const TextStyle(
                                              color: accentCyan, fontSize: 12),
                                        ),
                                        Text(
                                          _reminders.remainingLabel(slot),
                                          style: TextStyle(
                                            color: soon
                                                ? const Color(0xFFFF8A80)
                                                : textMuted,
                                            fontSize: 11,
                                            fontWeight: soon
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Kaldır',
                                    onPressed: () =>
                                        _toggleReminder(slot, setModal),
                                    icon: const Icon(Icons.delete_outline,
                                        color: textMuted),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _openScheduleSheet();
                    },
                    icon: const Icon(Icons.add_alarm_rounded),
                    label: const Text('Yayın Akışından Hatırlatıcı Ekle'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- MENÜ ÇEKMECESİ ----------------

  Widget _buildDrawer() => Drawer(
        backgroundColor: const Color(0xFF0A1933),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Image.asset('assets/tpr_logo.png', width: 54, height: 54),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TÜRKİYE\nPOLİS RADYOSU',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Huzurun ve Güvenin Sesi',
                            style: TextStyle(color: textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: cardBorder.withAlpha(120)),
              _drawerTile(Icons.home_rounded, 'Ana Sayfa', () {
                Navigator.pop(context);
              }),
              _drawerTile(Icons.radio_rounded, 'Frekanslar', () {
                _openFromDrawer(() => _openFrequenciesSheet());
              }),
              _drawerTile(Icons.music_note_rounded, 'TSM Yayın', () {
                _openFromDrawer(_startTsmStream);
              }),
              _drawerTile(Icons.calendar_month_rounded, 'Programlar', () {
                _openFromDrawer(_openProgramsSheet);
              }),
              _drawerTile(Icons.sensors_rounded, 'Yayın Akışı', () {
                _openFromDrawer(() => _openScheduleSheet());
              }),
              _drawerTile(Icons.star_rounded, 'Favori Frekanslar', () {
                _openFromDrawer(
                    () => _openFrequenciesSheet(initialOnlyFavs: true));
              }),
              _drawerTile(
                  Icons.notifications_active_rounded, 'Hatırlatıcılarım', () {
                _openFromDrawer(_openRemindersSheet);
              }),
              _drawerTile(Icons.mic_rounded, 'Kayıtlarım', () {
                _openFromDrawer(_openRecordingsSheet);
              }),
              _drawerTile(Icons.safety_check_rounded,
                  'Trafik Kuralları & Cezalar', () {
                _openFromDrawer(_openTrafficRulesSheet);
              }),
              _drawerTile(Icons.public_rounded, 'Sosyal Medyada Biz', () {
                _openFromDrawer(_openSocialMediaSheet);
              }),
              if (_batteryOptimized) ...[
                Divider(color: cardBorder.withAlpha(120)),
                _drawerTile(
                  Icons.battery_saver_rounded,
                  'Pil Kısıtlamasını Kaldır',
                  () {
                    _openFromDrawer(_requestBatteryExemption);
                  },
                ),
              ],
            ],
          ),
        ),
      );

  void _openFromDrawer(VoidCallback action) {
    Navigator.pop(context);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) action();
    });
  }

  Future<void> _openRecordingsSheet() async {
    Future<List<RecordingEntry>> loader = _recorder.listRecordings();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => _GlassSheet(
          title: 'Kayıtlarım',
          subtitle: 'Uygulama klasörü / recording alt klasörü',
          icon: Icons.mic_rounded,
          child: FutureBuilder<List<RecordingEntry>>(
            future: loader,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: accentCyan),
                );
              }
              final items = snap.data ?? const [];
              if (items.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.library_music_outlined,
                          size: 48, color: textMuted),
                      SizedBox(height: 12),
                      Text(
                        'Henüz yayın kaydı yok.',
                        style: TextStyle(color: textMuted),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Ana ekrandaki "Kaydet" butonuna dokunarak canlı yayını anlık kaydedebilirsiniz.',
                        style: TextStyle(color: textMuted, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final rec = items[i];
                  final isPlayingThis = _playingRecPath == rec.file.path;

                  Future<void> toggleThisRec() async {
                    if (isPlayingThis) {
                      await player.stop();
                      _playingRecPath = null;
                      if (ctx.mounted) setModal(() {});
                      return;
                    }
                    if (_wantPlay) {
                      await _stopPlayback();
                    }
                    try {
                      await player.stop();
                      await player.setAudioSource(
                        AudioSource.file(
                          rec.file.path,
                          tag: MediaItem(
                            id: rec.file.path,
                            title: rec.name,
                            artist: '$radioName (Kayıt)',
                            artUri: _artUri,
                          ),
                        ),
                      );
                      await player.setVolume(_volume);
                      _playingRecPath = rec.file.path;
                      if (ctx.mounted) setModal(() {});
                      unawaited(player.play().catchError((_) {}));
                      player.playerStateStream
                          .firstWhere((s) =>
                              s.processingState == ProcessingState.completed)
                          .then((_) {
                        if (_playingRecPath == rec.file.path) {
                          _playingRecPath = null;
                          if (ctx.mounted) setModal(() {});
                        }
                      }).catchError((_) {});
                    } catch (e) {
                      _playingRecPath = null;
                      if (ctx.mounted) setModal(() {});
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Kayıt dosyası oynatılamadı')),
                        );
                      }
                    }
                  }

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: toggleThisRec,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isPlayingThis
                              ? accentBlue.withAlpha(45)
                              : cardSurface.withAlpha(215),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isPlayingThis ? accentCyan : cardBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: toggleThisRec,
                              icon: Icon(
                                isPlayingThis
                                    ? Icons.stop_circle_rounded
                                    : Icons.play_circle_fill_rounded,
                                color: accentCyan,
                                size: 34,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rec.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  if (isPlayingThis)
                                    StreamBuilder<Duration>(
                                      stream: player.positionStream,
                                      builder: (context, posSnap) {
                                        final pos =
                                            posSnap.data ?? Duration.zero;
                                        final dur = player.duration;
                                        final posText = _formatRecDuration(pos);
                                        final durText = dur != null
                                            ? ' / ${_formatRecDuration(dur)}'
                                            : '';
                                        return Text(
                                          'Çalıyor • $posText$durText',
                                          style: const TextStyle(
                                            color: accentCyan,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        );
                                      },
                                    )
                                  else
                                    Text(
                                      '${rec.ext} • ${rec.sizeLabel}',
                                      style: const TextStyle(
                                        color: textMuted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Paylaş',
                              visualDensity: VisualDensity.compact,
                              onPressed: () async {
                                try {
                                  final ok = await _bgChannel.invokeMethod<bool>(
                                      'shareFile', rec.file.path);
                                  if (ok != true && ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                          content: Text('Dosya paylaşılamadı')),
                                    );
                                  }
                                } catch (_) {
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                          content: Text('Dosya paylaşılamadı')),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.share_rounded,
                                  color: accentCyan, size: 22),
                            ),
                            IconButton(
                              tooltip: 'Sil',
                              visualDensity: VisualDensity.compact,
                              onPressed: () async {
                                if (_playingRecPath == rec.file.path) {
                                  await player.stop();
                                  _playingRecPath = null;
                                }
                                await _recorder.deleteRecording(rec.file);
                                setModal(() {
                                  loader = _recorder.listRecordings();
                                });
                              },
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: textMuted, size: 22),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
    if (_playingRecPath != null) {
      await player.stop();
      _playingRecPath = null;
    }
  }

  Future<void> _openTrafficRulesSheet() async {
    String q = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final lq = q.toLowerCase();
          final items = trafficRuleAlerts.where((r) {
            if (lq.isEmpty) return true;
            return '${r.article} ${r.title} ${r.shortBanner} ${r.fine} ${r.extra}'
                .toLowerCase()
                .contains(lq);
          }).toList();

          return _GlassSheet(
            title: 'Trafik Kuralları & Cezalar',
            subtitle: 'Karayolları Trafik Kanunu güncel özet ceza rehberi',
            icon: Icons.safety_check_rounded,
            child: Column(
              children: [
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: amberBorder),
                    hintText: 'Kural, madde veya ceza ara (örn: hız, kemer)...',
                    hintStyle: const TextStyle(color: textMuted),
                    filled: true,
                    fillColor: cardSurface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: cardBorder),
                    ),
                  ),
                  onChanged: (v) => setModal(() => q = v),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: items.isEmpty
                      ? const Center(
                          child: Text(
                            'Sonuç bulunamadı',
                            style: TextStyle(color: textMuted),
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final r = items[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: cardSurface.withAlpha(215),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: amberBorder.withAlpha(110),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: amberBorder.withAlpha(45),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: amberBorder.withAlpha(150),
                                          ),
                                        ),
                                        child: Text(
                                          r.article,
                                          style: const TextStyle(
                                            color: amberBorder,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        'Ceza: ${r.fine}',
                                        style: const TextStyle(
                                          color: Color(0xFFFF8A80),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (r.discountedFine != '—') ...[
                                        const SizedBox(width: 10),
                                        Text(
                                          '(%25 İndirimli: ${r.discountedFine})',
                                          style: const TextStyle(
                                            color: accentCyan,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    r.extra,
                                    style: const TextStyle(
                                      color: textMuted,
                                      fontSize: 12,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icon, color: accentCyan),
        title: Text(
          title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w500),
        ),
        onTap: onTap,
      );

  // ---------------- ANA EKRAN ----------------

  Widget _buildTopBar(bool hasRedDot) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Kayıtlarım',
                onPressed: _openRecordingsSheet,
                icon: Icon(
                  _recorder.isRecording
                      ? Icons.fiber_manual_record_rounded
                      : Icons.library_music_outlined,
                  color: _recorder.isRecording ? liveRed : Colors.white,
                  size: 24,
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Hatırlatıcılarım',
                    onPressed: _openRemindersSheet,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                  if (hasRedDot)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: liveRed,
                          shape: BoxShape.circle,
                          border: Border.all(color: bgDarkTop, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: liveRed.withAlpha(190),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      );

  Widget _buildHeader({required bool compact}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/tpr_logo.png',
              width: compact ? 54 : 66,
              height: compact ? 54 : 66,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'TÜRKİYE\nPOLİS RADYOSU',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 16.5 : 19.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Huzurun ve Güvenin Sesi',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildPlayerSection(ScheduleSlot? currentSlot,
          {required bool compact}) =>
      StreamBuilder<PlayerState>(
        stream: player.playerStateStream,
        builder: (context, snapshot) {
          final st = snapshot.data;
          final active = _wantPlay;
          final playing = st?.playing ?? false;
          final loading = active &&
              (_reconnecting ||
                  st?.processingState == ProcessingState.loading ||
                  st?.processingState == ProcessingState.buffering ||
                  !playing);
          final isLivePlaying = active && !loading;

          final nowPlayingText = statusMessage ??
              (currentSlot != null
                  ? 'Polis Radyosu - ${currentSlot.title}'
                  : 'Polis Radyosu - Canlı Yayın');

          final specHeight = compact ? 136.0 : 158.0;
          final btnSize = compact ? 74.0 : 86.0;

          final recBytes = _recorder.bytesWritten;
          final recSizeStr = recBytes >= 1024 * 1024
              ? '${(recBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
              : '${(recBytes / 1024).round()} KB';
          final recLabel = _recorder.isRecording
              ? 'Durdur ${_formatRecDuration(_recorder.elapsed)} ($recSizeStr)'
              : 'Kaydet';

          return Column(
            children: [
              SizedBox(
                height: specHeight,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation:
                          Listenable.merge([_waveCtrl, _spectrumNotifier]),
                      builder: (context, child) => CustomPaint(
                        size: Size(double.infinity, specHeight),
                        painter: _EqualizerPainter(
                          phase: _waveCtrl.value,
                          active: isLivePlaying,
                          spectrum: _spectrumNotifier.value,
                          hasRealSpectrum: _hasRealSpectrum,
                          volume: _volume,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        width: btnSize,
                        height: btnSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF56CCF2),
                              Color(0xFF2F6BCE),
                              Color(0xFF4C5FD5),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withAlpha(165),
                            width: 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accentCyan
                                  .withAlpha(isLivePlaying ? 145 : 90),
                              blurRadius: isLivePlaying ? 26 : 16,
                              spreadRadius: isLivePlaying ? 3 : 1,
                            ),
                          ],
                        ),
                        child: Center(
                          child: loading
                              ? const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3.0,
                                  ),
                                )
                              : Icon(
                                  active
                                      ? Icons.stop_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: compact ? 42 : 48,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // KOMPAKT ULUSAL YAYIN / TSM YAYINI SWITCH ANAHTARI
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 276),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: cardSurface.withAlpha(215),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cardBorder.withAlpha(185)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectChannel(false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 8),
                            decoration: BoxDecoration(
                              gradient: !_isTsm
                                  ? LinearGradient(
                                      colors: [
                                        accentBlue.withAlpha(140),
                                        accentCyan.withAlpha(110),
                                      ],
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(20),
                              border: !_isTsm
                                  ? Border.all(
                                      color: accentCyan.withAlpha(220),
                                      width: 1.1,
                                    )
                                  : null,
                              boxShadow: !_isTsm
                                  ? [
                                      BoxShadow(
                                        color: accentCyan.withAlpha(70),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.satellite_alt_rounded,
                                  size: 15,
                                  color: !_isTsm ? accentCyan : textMuted,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'Ulusal Yayın',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: !_isTsm ? Colors.white : textMuted,
                                      fontSize: 12,
                                      fontWeight: !_isTsm
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectChannel(true),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 8),
                            decoration: BoxDecoration(
                              gradient: _isTsm
                                  ? LinearGradient(
                                      colors: [
                                        accentBlue.withAlpha(140),
                                        accentCyan.withAlpha(110),
                                      ],
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(20),
                              border: _isTsm
                                  ? Border.all(
                                      color: accentCyan.withAlpha(220),
                                      width: 1.1,
                                    )
                                  : null,
                              boxShadow: _isTsm
                                  ? [
                                      BoxShadow(
                                        color: accentCyan.withAlpha(70),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.music_note_rounded,
                                  size: 15,
                                  color: _isTsm ? accentCyan : textMuted,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'TSM Yayını',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _isTsm ? Colors.white : textMuted,
                                      fontSize: 12,
                                      fontWeight: _isTsm
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              // CANLI YAYIN rozeti + Anlık Kaydet butonu yan yana
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E1824).withAlpha(230),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: liveRed.withAlpha(isLivePlaying ? 235 : 140),
                        width: 1.2,
                      ),
                      boxShadow: isLivePlaying
                          ? [
                              BoxShadow(
                                color: liveRed.withAlpha(120),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isLivePlaying
                                ? const Color(0xFFFF5252)
                                : Colors.red.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'CANLI YAYIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _toggleRecording,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 4),
                      decoration: BoxDecoration(
                        color: _recorder.isRecording
                            ? liveRed.withAlpha(220)
                            : cardSurface.withAlpha(220),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _recorder.isRecording ? Colors.white70 : cardBorder,
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _recorder.isRecording
                                ? Icons.stop_rounded
                                : Icons.fiber_manual_record_rounded,
                            color: _recorder.isRecording
                                ? Colors.white
                                : const Color(0xFFFF5252),
                            size: 13,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            recLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (!_isTsm) ...[
                const SizedBox(height: 5),
                Text(
                  active ? 'Şu An Çalıyor' : 'Dinlemek İçin Dokunun',
                  style: const TextStyle(color: textMuted, fontSize: 11.5),
                ),
                Text(
                  nowPlayingText,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else if (statusMessage != null) ...[
                const SizedBox(height: 4),
                Text(
                  statusMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: accentCyan,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          );
        },
      );

  Widget _buildVolumeBar() => SizedBox(
        height: 34,
        child: Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              tooltip: _volume == 0 ? 'Sesi Aç' : 'Sessize Al',
              onPressed: _toggleMute,
              icon: Icon(
                _volume == 0
                    ? Icons.volume_off_rounded
                    : Icons.volume_down_rounded,
                color: textMuted,
                size: 20,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4.5,
                  activeTrackColor: accentCyan,
                  inactiveTrackColor: const Color(0xFF23385B),
                  thumbColor: Colors.white,
                  overlayColor: accentCyan.withAlpha(55),
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 8),
                ),
                child: Slider(
                  value: _volume,
                  min: 0,
                  max: 1,
                  onChanged: _setVolume,
                ),
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              tooltip: 'Sesi Artır',
              onPressed: () => _setVolume((_volume + 0.15).clamp(0, 1)),
              icon: const Icon(
                Icons.volume_up_rounded,
                color: textMuted,
                size: 20,
              ),
            ),
          ],
        ),
      );

  Widget _buildMenuGrid() => Column(
        children: [
          _MenuCard(
            icon: Icons.radio_rounded,
            label: 'Frekanslar',
            centered: true,
            onTap: () => _openFrequenciesSheet(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MenuCard(
                  icon: Icons.calendar_month_rounded,
                  label: 'Programlar',
                  onTap: _openProgramsSheet,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MenuCard(
                  icon: Icons.sensors_rounded,
                  label: 'Yayın Akışı',
                  onTap: () => _openScheduleSheet(),
                ),
              ),
            ],
          ),
        ],
      );

  Widget _buildTrafficBanner() => GestureDetector(
        onTap: _openTrafficRulesSheet,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF3E2D1E).withAlpha(225),
                const Color(0xFF28201E).withAlpha(225),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: amberBorder.withAlpha(220), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: amberBorder.withAlpha(40),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.safety_check_rounded,
                  color: amberBorder, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(_tipIndex),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TRAFİK UYARISI • ${trafficRuleAlerts[_tipIndex].article}',
                        style: const TextStyle(
                          color: amberBorder,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        trafficRuleAlerts[_tipIndex].shortBanner,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.2,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  color: amberBorder, size: 20),
            ],
          ),
        ),
      );

  Widget _buildSocialBar() => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _openSocialMediaSheet,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cardSurface.withAlpha(220),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorder.withAlpha(190)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.public_rounded, color: accentCyan, size: 20),
                SizedBox(width: 8),
                Text(
                  'Sosyal Medyada Biz',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.keyboard_arrow_up_rounded,
                    color: accentCyan, size: 20),
              ],
            ),
          ),
        ),
      );

  Future<void> _openSocialMediaSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final size = MediaQuery.of(ctx).size;
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 680,
              maxHeight: size.height * 0.88,
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0E2142), Color(0xFF071326)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                border: Border(top: BorderSide(color: cardBorder, width: 1.2)),
              ),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cardBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.public_rounded,
                              color: accentCyan, size: 24),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sosyal Medyada Biz',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Resmi iletişim ve sosyal medya hesaplarımız',
                                  style:
                                      TextStyle(color: textMuted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded,
                                color: textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'WhatsApp',
                              label: 'WhatsApp',
                              onTap: () => openLink(context, whatsappUrl),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF25D366),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.chat_rounded,
                                    color: Colors.white, size: 18),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'Instagram',
                              label: 'Instagram',
                              onTap: () => openLink(context, instagramUrl),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    begin: Alignment.bottomLeft,
                                    end: Alignment.topRight,
                                    colors: [
                                      Color(0xFFFEDA75),
                                      Color(0xFFD62976),
                                      Color(0xFF4F5BD5),
                                    ],
                                  ),
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 18),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'Facebook',
                              label: 'Facebook',
                              onTap: () => openLink(context, facebookUrl),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1877F2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text(
                                    'f',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'X',
                              label: 'X',
                              onTap: () => openLink(context, xUrl),
                              child: const Text(
                                '𝕏',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'YouTube',
                              label: 'YouTube',
                              onTap: () => openLink(context, youtubeUrl),
                              child: Container(
                                width: 34,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF0000),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(Icons.play_arrow_rounded,
                                    color: Colors.white, size: 19),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SocialTile(
                              tooltip: 'NSosyal',
                              label: 'NSosyal',
                              onTap: () => openLink(context, nsosyalUrl),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    colors: [accentCyan, accentBlue],
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'N',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBatteryHint() => _batteryOptimized
      ? Padding(
          padding: const EdgeInsets.only(top: 4),
          child: TextButton.icon(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: textMuted,
            ),
            onPressed: _requestBatteryExemption,
            icon: const Icon(Icons.battery_saver_rounded,
                size: 16, color: amberBorder),
            label: const Text(
              'Arka planda kesilmemesi için pil kısıtlamasını kaldır',
              style: TextStyle(fontSize: 11.5),
            ),
          ),
        )
      : const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final currentSlot = getCurrentScheduleSlot();
    final hasRedDot = _reminders.hasUpcomingSoon();

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgDarkTop, bgDarkMid, bgDarkBot],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _AmbientBgPainter()),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 600;
                  final isCompactH = constraints.maxHeight < 680;
                  final hPad = isWide ? 24.0 : 18.0;

                  if (isWide) {
                    // YATAY TELEFON / TABLET: 2 SÜTUNLU DÜZEN
                    return Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: hPad, vertical: 6),
                      child: Column(
                        children: [
                          _buildTopBar(hasRedDot),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1040),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _buildHeader(compact: true),
                                            const SizedBox(height: 6),
                                            _buildPlayerSection(currentSlot,
                                                compact: true),
                                            _buildVolumeBar(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 22),
                                    Expanded(
                                      flex: 5,
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _buildMenuGrid(),
                                            const SizedBox(height: 12),
                                            _buildTrafficBanner(),
                                            const SizedBox(height: 12),
                                            _buildSocialBar(),
                                            _buildBatteryHint(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // DİKEY TELEFON (KÜÇÜK / ORTA / BÜYÜK EKRANLAR - TEK EKRANDA SIĞAR)
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildTopBar(hasRedDot),
                            _buildHeader(compact: isCompactH),
                            _buildPlayerSection(currentSlot,
                                compact: isCompactH),
                            _buildVolumeBar(),
                            const SizedBox(height: 4),
                            _buildMenuGrid(),
                            const SizedBox(height: 8),
                            _buildTrafficBanner(),
                            const SizedBox(height: 8),
                            _buildSocialBar(),
                            _buildBatteryHint(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- YARDIMCI WIDGET VE PAINTER'LAR ----------------

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool centered;
  const _MenuCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: cardSurface.withAlpha(215),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorder.withAlpha(180)),
            ),
            child: Row(
              mainAxisAlignment: centered
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(icon, color: accentCyan, size: 21),
                const SizedBox(width: 9),
                if (centered)
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _SocialTile extends StatelessWidget {
  final String tooltip;
  final String? label;
  final VoidCallback onTap;
  final Widget child;
  const _SocialTile({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.label,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              height: label != null ? 72 : 48,
              decoration: BoxDecoration(
                color: cardSurface.withAlpha(215),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorder.withAlpha(170)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  child,
                  if (label != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      label!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}

class _GlassSheet extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;
  const _GlassSheet({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Container(
          height: size.height * (isLandscape ? 0.92 : 0.84),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0E2142), Color(0xFF071326)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            border: Border(top: BorderSide(color: cardBorder, width: 1.2)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(icon, color: accentCyan, size: 25),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          subtitle,
                          style:
                              const TextStyle(color: textMuted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmbientBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.15),
        radius: 0.7,
        colors: [
          accentBlue.withAlpha(36),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EqualizerPainter extends CustomPainter {
  final double phase;
  final bool active;
  final List<double> spectrum;
  final bool hasRealSpectrum;
  final double volume;

  const _EqualizerPainter({
    required this.phase,
    required this.active,
    required this.spectrum,
    required this.hasRealSpectrum,
    required this.volume,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final t = phase * 2 * math.pi;
    final volScale = active ? (0.18 + 0.82 * volume) : 1.0;
    final scale = (size.height / 210.0).clamp(0.62, 1.0);

    // Bas enerjisi (ilk 6 bant ortalaması) - halkaya nefes efekti verir
    double bass = 0.0;
    if (active && hasRealSpectrum && spectrum.length >= 6) {
      for (int i = 0; i < 6; i++) {
        bass += spectrum[i];
      }
      bass = (bass / 6.0) * volScale;
    } else if (active) {
      bass = (0.35 + 0.25 * math.sin(t).abs()) * volScale;
    }

    // Dinamik dış halkalar (yüksekliğe orantılı)
    final innerRingR = (70.0 + bass * 4.0) * scale;
    final outerRingR = (90.0 + bass * 6.5) * scale;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3 + bass * 1.0
      ..color = accentCyan.withAlpha((65 + bass * 115).round().clamp(40, 220));
    canvas.drawCircle(center, innerRingR, ringPaint);
    canvas.drawCircle(
      center,
      outerRingR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = accentBlue.withAlpha((35 + bass * 85).round().clamp(25, 160)),
    );

    // Dairesel 64 çubuklu spektrum
    const count = 64;
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi - math.pi / 2;
      double amp;
      if (active && hasRealSpectrum && spectrum.length >= 32) {
        final mirrorIdx = i < 32 ? i : (63 - i);
        amp = (spectrum[mirrorIdx] * volScale).clamp(0.0, 1.0);
      } else if (active) {
        amp = (0.35 +
                0.35 * math.sin(t + i * 0.45).abs() +
                0.20 * math.cos(t * 2 - i * 0.8).abs()) *
            volScale;
      } else {
        amp = 0.12 + 0.10 * math.sin(i * 0.6).abs();
      }

      final barLen = (5.0 + amp * (active ? 26.0 : 9.0)) * scale;
      final r1 = innerRingR + 2.0;
      final r2 = r1 + barLen;
      final p1 = Offset(
        center.dx + r1 * math.cos(angle),
        center.dy + r1 * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + r2 * math.cos(angle),
        center.dy + r2 * math.sin(angle),
      );
      final color = Color.lerp(
        accentCyan,
        accentPurple,
        (math.sin(angle) + 1) / 2,
      )!;
      final paint = Paint()
        ..color = color
            .withAlpha(active ? (135 + amp * 115).round().clamp(110, 255) : 95)
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, paint);
    }

    // Sol ve sağa uzanan yatay spektrum dalgaları
    const sideCount = 12;
    for (final dir in [-1.0, 1.0]) {
      for (int i = 0; i < sideCount; i++) {
        final x = center.dx + dir * ((104 + i * 7.0) * scale);
        if (x < 6 || x > size.width - 6) continue;
        final decay = (1.0 - i / sideCount).clamp(0.18, 1.0);
        double amp;
        if (active && hasRealSpectrum && spectrum.length >= 32) {
          final bandIdx = ((i * 2.4).round()).clamp(0, 31);
          amp = (spectrum[bandIdx] * volScale).clamp(0.0, 1.0) * decay;
        } else if (active) {
          amp = (0.30 + 0.65 * math.sin(t * 1.5 - i * 0.65).abs()) *
              decay *
              volScale;
        } else {
          amp = (0.18 + 0.22 * math.cos(i * 0.7).abs()) * decay;
        }
        final halfH = (4.5 + amp * (active ? 38.0 : 16.0)) * scale;
        final color = Color.lerp(accentCyan, accentPurple, i / sideCount)!;
        final paint = Paint()
          ..color = color.withAlpha((195 * decay).round())
          ..strokeWidth = 2.3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(x, center.dy - halfH),
          Offset(x, center.dy + halfH),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EqualizerPainter old) =>
      old.phase != phase ||
      old.active != active ||
      old.volume != volume ||
      old.hasRealSpectrum != hasRealSpectrum ||
      old.spectrum != spectrum;
}

