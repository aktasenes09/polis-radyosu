import 'dart:async';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const streamUrl = 'https://m.egm.gov.tr:8093/;';
const radioName = 'Türkiye Polis Radyosu';
const whatsappUrl = 'https://wa.me/905521550006';
const socials = [
  ('Instagram', Icons.camera_alt, 'https://www.instagram.com/polisradyosutr'),
  ('X', Icons.alternate_email, 'https://x.com/polisradyosutr'),
  ('NSosyal', Icons.public, 'https://nsosyal.com/polisradyosutr'),
];

const _bgChannel = MethodChannel('tr.gov.egm.polis_radyosu/background');

Future<void> openLink(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı')));
  }
}

const navy = Color(0xFF0B2A5B);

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
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'tr.gov.egm.polis_radyosu.audio',
      androidNotificationChannelName: radioName,
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ).timeout(const Duration(seconds: 5));
  } catch (_) {}
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: radioName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: navy),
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

class _SplashState extends State<Splash> {
  static const line1 = radioName;
  static const line2 = 'Huzurun ve Güvenin Sesi';
  double logoOpacity = 0;
  int n1 = 0, n2 = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => logoOpacity = 1);
    });
    Future.delayed(const Duration(milliseconds: 1000), _type);
  }

  void _type() {
    timer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (!mounted) return t.cancel();
      setState(() {
        if (n1 < line1.length) {
          n1++;
        } else if (n2 < line2.length) {
          n2++;
        } else {
          t.cancel();
          Future.delayed(const Duration(milliseconds: 900), () {
            if (!mounted) return;
            Navigator.of(context).pushReplacement(PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const Home(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ));
          });
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cursor = (n1 < line1.length || n2 < line2.length) ? '|' : '';
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedOpacity(
              opacity: logoOpacity,
              duration: const Duration(milliseconds: 900),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Image.asset('assets/logo.jpg', width: 180, height: 180),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 34,
              child: Text(
                line1.substring(0, n1) + (n2 == 0 ? cursor : ''),
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: navy),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 26,
              child: Text(
                line2.substring(0, n2) + (n2 > 0 ? cursor : ''),
                style: const TextStyle(
                    fontSize: 17, fontStyle: FontStyle.italic, color: Colors.black54),
              ),
            ),
          ],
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

class _HomeState extends State<Home> with WidgetsBindingObserver {
  late final AudioPlayer player;
  int tab = 0;
  List<Freq> freqs = [];
  Set<String> favs = {};
  String query = '';
  String? statusMessage;
  SharedPreferences? prefs;
  Uri? _artUri;

  bool _wantPlay = false;
  bool _reconnecting = false;
  bool _interrupted = false;
  bool _batteryOptimized = false;
  int _retryCount = 0;
  double _volume = 1.0;
  double _lastNonZeroVolume = 1.0;

  Timer? _reconnectTimer;
  Timer? _bufferingWatchdog;
  StreamSubscription<PlaybackEvent>? _eventSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    player = AudioPlayer(
      userAgent: 'TurkiyePolisRadyosu/1.0 (Android; Flutter)',
      handleInterruptions: true,
      androidApplyAudioAttributes: true,
      handleAudioSessionActivation: true,
      audioLoadConfiguration: const AudioLoadConfiguration(
        androidLoadControl: AndroidLoadControl(
          minBufferDuration: Duration(seconds: 20),
          maxBufferDuration: Duration(seconds: 60),
          bufferForPlaybackDuration: Duration(seconds: 3),
          bufferForPlaybackAfterRebufferDuration: Duration(seconds: 5),
          prioritizeTimeOverSizeThresholds: true,
        ),
        darwinLoadControl: DarwinLoadControl(
          preferredForwardBufferDuration: Duration(seconds: 20),
        ),
      ),
    );
    _init();
  }

  Future<void> _init() async {
    prefs = await SharedPreferences.getInstance();
    favs = (prefs!.getStringList('favs') ?? []).toSet();
    _volume = (prefs!.getDouble('volume') ?? 1.0).clamp(0.0, 1.0);
    if (_volume > 0) _lastNonZeroVolume = _volume;
    await player.setVolume(_volume);
    freqs = await loadFreqs();
    _artUri = await _prepareLogoUri();
    await _configureAudioSession();
    await _checkBatteryOptimization();

    _eventSub = player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace st) {
        if (_wantPlay) {
          _scheduleReconnect('Bağlantı koptu, yeniden bağlanılıyor...');
        }
      },
    );

    _stateSub = player.playerStateStream.listen((state) {
      if (!_wantPlay) {
        _bufferingWatchdog?.cancel();
        return;
      }

      // Bildirim üzerinden kullanıcı duraklattıysa zorla devam ettirme
      if (!state.playing &&
          state.processingState == ProcessingState.ready &&
          !_reconnecting &&
          !_interrupted) {
        _stopPlayback();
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
        if (_wantPlay) {
          _stopPlayback();
        }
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
      if (_wantPlay &&
          !_reconnecting &&
          !player.playing &&
          !_interrupted) {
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
      if (_wantPlay) {
        _connectAndPlay();
      }
    });
  }

  Future<void> _setLocks(bool acquire) async {
    if (!Platform.isAndroid) return;
    try {
      await _bgChannel.invokeMethod(acquire ? 'acquireLocks' : 'releaseLocks');
    } catch (_) {}
  }

  Future<void> _connectAndPlay() async {
    if (!_wantPlay) return;
    _bufferingWatchdog?.cancel();
    _reconnectTimer?.cancel();
    _reconnecting = true;
    await _setLocks(true);
    try {
      await player.stop();
      await player.setAudioSource(
        AudioSource.uri(
          Uri.parse(streamUrl),
          headers: const {
            'Cache-Control': 'no-cache',
            'Icy-MetaData': '1',
          },
          tag: MediaItem(
            id: streamUrl,
            title: radioName,
            artist: 'Canlı Yayın',
            artUri: _artUri,
          ),
        ),
        preload: true,
      );
      if (!_wantPlay) return;
      await player.setVolume(_volume);
      _reconnecting = false;
      _startBufferingWatchdog();
      unawaited(player.play().catchError((_) {
        if (_wantPlay) {
          _scheduleReconnect('Bağlantı koptu, yeniden bağlanılıyor...');
        }
      }));
    } catch (_) {
      if (_wantPlay) {
        _scheduleReconnect('Bağlantı kurulamadı, tekrar deneniyor...');
      }
    }
  }

  Future<void> _stopPlayback() async {
    _wantPlay = false;
    _reconnecting = false;
    _interrupted = false;
    _retryCount = 0;
    _reconnectTimer?.cancel();
    _bufferingWatchdog?.cancel();
    await _setLocks(false);
    try {
      await player.stop();
    } catch (_) {}
    if (mounted) setState(() => statusMessage = null);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reconnectTimer?.cancel();
    _bufferingWatchdog?.cancel();
    _eventSub?.cancel();
    _stateSub?.cancel();
    _interruptionSub?.cancel();
    _noisySub?.cancel();
    _setLocks(false);
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_wantPlay) {
      await _stopPlayback();
    } else {
      _wantPlay = true;
      _retryCount = 0;
      if (mounted) setState(() => statusMessage = 'Bağlanıyor...');
      await _connectAndPlay();
    }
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

  void _fav(Freq f) {
    setState(() => favs.contains(f.key) ? favs.remove(f.key) : favs.add(f.key));
    prefs?.setStringList('favs', favs.toList());
  }

  Widget _player() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Image.asset('assets/logo.jpg', width: 220, height: 220),
            ),
            const SizedBox(height: 24),
            const Text(radioName,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (c, s) {
                final st = s.data;
                final active = _wantPlay;
                final playing = st?.playing ?? false;
                final loading = active &&
                    (_reconnecting ||
                        st?.processingState == ProcessingState.loading ||
                        st?.processingState == ProcessingState.buffering ||
                        !playing);
                final label = statusMessage ??
                    (!active
                        ? 'Durduruldu'
                        : loading
                            ? 'Bağlanıyor...'
                            : 'Canlı yayın çalıyor');
                return Column(children: [
                  Text(label, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: FilledButton(
                      style:
                          FilledButton.styleFrom(shape: const CircleBorder()),
                      onPressed: _toggle,
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Icon(active ? Icons.stop : Icons.play_arrow,
                              size: 56),
                    ),
                  ),
                ]);
              },
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Row(
                children: [
                  IconButton(
                    tooltip: _volume == 0 ? 'Sesi Aç' : 'Sessize Al',
                    onPressed: _toggleMute,
                    icon: Icon(
                      _volume == 0
                          ? Icons.volume_off
                          : _volume < 0.5
                              ? Icons.volume_down
                              : Icons.volume_up,
                      color: navy,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _volume,
                      min: 0,
                      max: 1,
                      activeColor: navy,
                      onChanged: _setVolume,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${(_volume * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white),
              onPressed: () => openLink(context, whatsappUrl),
              icon: const Icon(Icons.chat),
              label: const Text('WhatsApp\'a Yaz'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final s in socials)
                  OutlinedButton.icon(
                    onPressed: () => openLink(context, s.$3),
                    icon: Icon(s.$2, size: 18),
                    label: Text(s.$1),
                  ),
              ],
            ),
            if (_batteryOptimized) ...[
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: _requestBatteryExemption,
                icon: const Icon(Icons.battery_saver, size: 18),
                label: const Text(
                  'Ekran kapalıyken kesilmemesi için pil kısıtlamasını kaldır',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      );

  Widget _list({required bool onlyFavs}) {
    final q = query.toLowerCase();
    final items = freqs.where((f) {
      if (onlyFavs && !favs.contains(f.key)) return false;
      return '${f.il} ${f.ilce}'.toLowerCase().contains(q) ||
          f.mhz.contains(q);
    }).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'İl, ilçe veya frekans ara',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? Center(
                child: Text(onlyFavs ? 'Henüz favori yok' : 'Sonuç bulunamadı'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (c, i) {
                  final f = items[i];
                  final fav = favs.contains(f.key);
                  return ListTile(
                    title: Text(f.ilce == f.il ? f.il : '${f.il} / ${f.ilce}'),
                    subtitle: Text('${f.mhz} FM'),
                    trailing: IconButton(
                      icon: Icon(fav ? Icons.star : Icons.star_border,
                          color: fav ? Colors.amber : null),
                      onPressed: () => _fav(f),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_player(), _list(onlyFavs: false), _list(onlyFavs: true)];
    return Scaffold(
      appBar: AppBar(
        title: const Text(radioName),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: tab == 0
            ? Center(child: SingleChildScrollView(child: pages[0]))
            : pages[tab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() {
          tab = i;
          query = '';
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.radio), label: 'Dinle'),
          NavigationDestination(icon: Icon(Icons.cell_tower), label: 'Frekanslar'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Favoriler'),
        ],
      ),
    );
  }
}
