import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WaystoneMusicApp());
}

class WaystoneMusicApp extends StatelessWidget {
  const WaystoneMusicApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'WAYSTONE MUSIC',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF090B10),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF9B7BFF),
            brightness: Brightness.dark,
            surface: const Color(0xFF151923),
          ),
        ),
        home: const MusicHome(),
      );
}

class MusicTrack {
  const MusicTrack(this.name, this.path, {this.bytes, this.size = 0});
  final String name;
  final String path;
  final Uint8List? bytes;
  final int size;
}

class MusicHome extends StatefulWidget {
  const MusicHome({super.key});
  @override
  State<MusicHome> createState() => _MusicHomeState();
}

class _MusicHomeState extends State<MusicHome> {
  final AudioPlayer player = AudioPlayer();
  final List<MusicTrack> tracks = [];
  final TextEditingController search = TextEditingController();
  int tab = 0;
  int? current;
  bool playing = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  String? error;

  @override
  void initState() {
    super.initState();
    player.onPositionChanged.listen((v) { if (mounted) setState(() => position = v); });
    player.onDurationChanged.listen((v) { if (mounted) setState(() => duration = v); });
    player.onPlayerStateChanged.listen((v) { if (mounted) setState(() => playing = v == PlayerState.playing); });
    player.onPlayerComplete.listen((_) => nextTrack());
  }

  @override
  void dispose() {
    search.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> importMusic() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
        withData: kIsWeb,
      );
      if (result == null) return;
      setState(() {
        for (final f in result.files) {
          if (kIsWeb ? f.bytes != null : f.path != null) {
            final path = f.path ?? f.name;
            if (!tracks.any((t) => t.name == f.name && t.path == path)) {
              tracks.add(MusicTrack(f.name, path, bytes: f.bytes, size: f.size));
            }
          }
        }
        error = null;
      });
    } catch (e) {
      setState(() => error = 'Import failed: $e');
    }
  }

  Future<void> playTrack(int index) async {
    final track = tracks[index];
    try {
      if (kIsWeb) {
        if (track.bytes == null) throw StateError('Browser did not provide audio bytes.');
        await player.play(BytesSource(track.bytes!, mimeType: mimeType(track.name)));
      } else {
        await player.play(DeviceFileSource(track.path));
      }
      setState(() { current = index; error = null; });
    } catch (e) {
      setState(() => error = 'Playback failed: $e');
    }
  }

  String? mimeType(String name) {
    final ext = name.split('.').last.toLowerCase();
    const map = {'mp3':'audio/mpeg','wav':'audio/wav','m4a':'audio/mp4','aac':'audio/aac','ogg':'audio/ogg','flac':'audio/flac'};
    return map[ext];
  }

  Future<void> togglePlay() async {
    if (playing) {
      await player.pause();
    } else if (current != null) {
      await player.resume();
    } else if (tracks.isNotEmpty) {
      await playTrack(0);
    }
  }

  Future<void> nextTrack() async {
    if (tracks.isNotEmpty) await playTrack(((current ?? -1) + 1) % tracks.length);
  }

  List<MusicTrack> get visibleTracks {
    final q = search.text.trim().toLowerCase();
    return q.isEmpty ? tracks : tracks.where((t) => t.name.toLowerCase().contains(q)).toList();
  }

  String clock(Duration d) => d.inMinutes.remainder(60).toString().padLeft(2, '0') + ':' + d.inSeconds.remainder(60).toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      body: SafeArea(child: Row(children: [
        if (wide) sidebar(),
        Expanded(child: Column(children: [
          topBar(),
          Expanded(child: page()),
          playerBar(),
        ])),
      ])),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: tab.clamp(0, 3).toInt(),
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.library_music_outlined), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.download_outlined), label: 'Downloads'),
        ],
      ),
    );
  }

  Widget sidebar() => Container(
    width: 220,
    padding: const EdgeInsets.all(20),
    decoration: const BoxDecoration(color: Color(0xFF10131B), border: Border(right: BorderSide(color: Color(0xFF242936)))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.graphic_eq, color: Color(0xFFB49AFF), size: 30), SizedBox(width: 9), Text('WAYSTONE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2))]),
      const Padding(padding: EdgeInsets.only(left: 39), child: Text('M U S I C', style: TextStyle(color: Color(0xFFB49AFF), fontSize: 10))),
      const SizedBox(height: 34),
      nav(0, Icons.home_outlined, 'Home'),
      nav(1, Icons.search, 'Search'),
      nav(2, Icons.library_music_outlined, 'Your Library'),
      const SizedBox(height: 18),
      const Text('YOUR MUSIC', style: TextStyle(color: Colors.white38, fontSize: 11)),
      nav(3, Icons.download_outlined, 'Downloads'),
      const Spacer(),
      const Text('Your music. Your space.', style: TextStyle(color: Colors.white38, fontSize: 11)),
    ]),
  );

  Widget nav(int index, IconData icon, String label) => ListTile(
    dense: true,
    selected: tab == index,
    selectedTileColor: const Color(0xFF29223D),
    leading: Icon(icon, color: tab == index ? const Color(0xFFB49AFF) : Colors.white60),
    title: Text(label),
    onTap: () => setState(() => tab = index),
  );

  Widget topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(22, 16, 22, 10),
    child: Row(children: [
      const Text('YOUR SOUND. YOUR SPACE.', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.4)),
      const Spacer(),
      FilledButton.icon(onPressed: importMusic, icon: const Icon(Icons.add), label: const Text('Add music')),
    ]),
  );

  Widget page() {
    if (tab == 1 || tab == 2 || tab == 3) return libraryPage();
    return homePage();
  }

  Widget homePage() => ListView(padding: const EdgeInsets.all(24), children: [
    const Text('Good music,', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
    const Text('good mood.', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFFB49AFF))),
    const SizedBox(height: 10),
    const Text('Your personal music space starts here.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 26),
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF30264D), Color(0xFF171B2A)]), borderRadius: BorderRadius.circular(20)),
      child: const Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('BRING YOUR MUSIC', style: TextStyle(color: Color(0xFFD3C5FF), fontSize: 11, letterSpacing: 1.4)),
          SizedBox(height: 9),
          Text('Your library,\nyour rules.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          SizedBox(height: 8),
          Text('Import audio files from your device and press play.', style: TextStyle(color: Colors.white70)),
        ])),
        Icon(Icons.album, size: 72, color: Color(0xFFB49AFF)),
      ]),
    ),
    const SizedBox(height: 28),
    sectionHeading('Recently added', tracks.length.toString() + ' tracks'),
    const SizedBox(height: 10),
    if (tracks.isEmpty) emptyState() else ...trackRows(tracks.take(6).toList()),
    if (error != null) errorWidget(),
  ]);

  Widget libraryPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 14),
      child: Text(tab == 1 ? 'Search your music' : tab == 3 ? 'Downloads' : 'Your Library', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
    ),
    if (tab == 1) Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: TextField(controller: search, onChanged: (_) => setState(() {}), decoration: InputDecoration(
        hintText: 'Search tracks...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF171B25),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      )),
    ),
    Expanded(child: visibleTracks.isEmpty ? emptyState() : ListView(padding: const EdgeInsets.symmetric(horizontal: 22), children: trackRows(visibleTracks))),
    if (error != null) errorWidget(),
  ]);

  Widget sectionHeading(String label, String trailing) => Row(children: [
    Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
    const Spacer(),
    Text(trailing, style: const TextStyle(color: Colors.white54, fontSize: 12)),
  ]);

  List<Widget> trackRows(List<MusicTrack> items) => items.map((track) {
    final index = tracks.indexOf(track);
    final active = index == current;
    final size = track.size > 0 ? (track.size / 1048576).toStringAsFixed(1) + ' MB' : 'Local audio';
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFF28213D), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.music_note, color: Color(0xFFB49AFF))),
      title: Text(track.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(size, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: IconButton(icon: Icon(active && playing ? Icons.pause_circle : Icons.play_circle, color: const Color(0xFFB49AFF), size: 30), onPressed: () => active && playing ? player.pause() : playTrack(index)),
      onTap: () => playTrack(index),
    );
  }).toList();

  Widget emptyState() => Center(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.library_music_outlined, size: 52, color: Colors.white30),
      const SizedBox(height: 12),
      const Text('Your music lives here', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('Add audio files from your device to start your library.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: importMusic, icon: const Icon(Icons.add), label: const Text('Import audio')),
    ]),
  ));

  Widget errorWidget() => Padding(padding: const EdgeInsets.all(10), child: Text(error!, style: const TextStyle(color: Colors.redAccent)));

  Widget playerBar() => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    decoration: const BoxDecoration(color: Color(0xFF11151E), border: Border(top: BorderSide(color: Color(0xFF292E3B)))),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        const Icon(Icons.graphic_eq, color: Color(0xFFB49AFF)),
        const SizedBox(width: 10),
        Expanded(child: Text(current == null ? 'Nothing playing' : tracks[current!].name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        IconButton(onPressed: nextTrack, icon: const Icon(Icons.skip_next)),
        IconButton(onPressed: togglePlay, icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 38, color: const Color(0xFFB49AFF))),
      ]),
      Row(children: [
        Text(clock(position), style: const TextStyle(fontSize: 10, color: Colors.white54)),
        Expanded(child: Slider(
          value: duration.inMilliseconds == 0 ? 0 : position.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble(),
          max: duration.inMilliseconds <= 0 ? 1 : duration.inMilliseconds.toDouble(),
          onChanged: duration.inMilliseconds == 0 ? null : (v) => player.seek(Duration(milliseconds: v.round())),
        )),
        Text(clock(duration), style: const TextStyle(fontSize: 10, color: Colors.white54)),
      ]),
    ]),
  );
}
