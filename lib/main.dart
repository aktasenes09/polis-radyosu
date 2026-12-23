import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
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
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final player = AudioPlayer();
  int tab = 0;
  List<Freq> freqs = [];
  Set<String> favs = {};
  String query = '';
  String? error;
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    prefs = await SharedPreferences.getInstance();
    favs = (prefs!.getStringList('favs') ?? []).toSet();
    freqs = await loadFreqs();
    player.playbackEventStream.listen((_) {}, onError: (e) {
      if (mounted) setState(() => error = 'Yayına bağlanılamadı');
    });
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool playing) async {
    setState(() => error = null);
    try {
      if (playing) {
        await player.stop();
      } else {
        await player.setAudioSource(AudioSource.uri(
          Uri.parse(streamUrl),
          tag: MediaItem(
            id: streamUrl,
            title: radioName,
            artist: 'Canlı Yayın',
            artUri: Uri.parse(
                'https://www.polisradyosu.pol.tr/favicon.ico'),
          ),
        ));
        player.play();
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Yayına bağlanılamadı');
    }
  }

  void _fav(Freq f) {
    setState(() => favs.contains(f.key) ? favs.remove(f.key) : favs.add(f.key));
    prefs?.setStringList('favs', favs.toList());
  }

  Widget _player() => Column(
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
              final playing = st?.playing ?? false;
              final loading = st?.processingState == ProcessingState.loading ||
                  st?.processingState == ProcessingState.buffering;
              return Column(children: [
                Text(error ??
                    (loading
                        ? 'Bağlanıyor...'
                        : playing
                            ? 'Canlı yayın çalıyor'
                            : 'Durduruldu')),
                const SizedBox(height: 24),
                SizedBox(
                  width: 96,
                  height: 96,
                  child: FilledButton(
                    style: FilledButton.styleFrom(shape: const CircleBorder()),
                    onPressed: () => _toggle(playing),
                    child: loading && playing
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Icon(playing ? Icons.stop : Icons.play_arrow,
                            size: 56),
                  ),
                ),
              ]);
            },
          ),
          const SizedBox(height: 28),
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
            children: [
              for (final s in socials)
                OutlinedButton.icon(
                  onPressed: () => openLink(context, s.$3),
                  icon: Icon(s.$2, size: 18),
                  label: Text(s.$1),
                ),
            ],
          ),
        ],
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
