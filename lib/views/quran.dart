import 'package:assets_audio_player/assets_audio_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/database/db.dart';
import 'package:monggo_sholat/core/routes/state_route.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/cores/component/toast.dart';
import 'package:monggo_sholat/models/surah_model_new.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/views/read_surah.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class Quran extends StatefulWidget {
  Quran({Key? key}) : super(key: key);

  @override
  _QuranState createState() => _QuranState();
}

class _QuranState extends State<Quran> {
  final _player = AssetsAudioPlayer();

  /// Index of the surah loaded in the player, or null when stopped.
  int? _current;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _player.playlistAudioFinished.listen((_) {
      if (mounted) setState(() => _current = null);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(int index) async {
    if (_current == index) {
      setState(() => _playing = !_playing);
      await (_playing ? _player.play() : _player.pause());
      return;
    }
    setState(() {
      _current = index;
      _playing = true;
    });
    try {
      await _player.open(Audio.network('${listSurah[index].audio}'));
    } catch (e) {
      debugPrint('Surah audio failed: $e');
      if (!mounted) return;
      setState(() => _current = null);
      toastBasic('Audio tidak dapat diputar');
    }
  }

  Future<void> _stop() async {
    setState(() => _current = null);
    await _player.stop();
  }

  List<SurahModelNova> listSurah = [];
  bool _loading = true;

  /// Shows the stored list right away, then replaces it with the API's.
  Future<void> _load(HomeViewModel model) async {
    if (listSurah.isEmpty) {
      setState(() => _loading = true);
      final stored = await LocalDb.sql.getSurah();
      if (!mounted) return;
      if (stored != null && stored.isNotEmpty) {
        setState(() {
          listSurah = stored;
          _loading = false;
        });
      }
    }
    await model.getSurah(context);
    if (!mounted) return;
    setState(() {
      listSurah = model.surah ?? listSurah;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (data) {
        // setState isn't allowed while this page is still building.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _load(data);
        });
      },
      builder: (context, data, child) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                  title: "Al-Qur'an", subtitle: 'Baca dan dengarkan murottal'),
              Expanded(
                child: _loading
                    ? const LoadingView()
                    : listSurah.isEmpty
                        ? EmptyView(onRetry: () => _load(data))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: listSurah.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => _item(index),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int index) {
    final x = listSurah[index];
    final loaded = _current == index;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      onTap: () => Go.to(ReadSurah(
          index: int.tryParse('${x.nomor}') ?? index + 1, arti: x.arti)),
      child: Row(
        children: [
          NumberBadge('${x.nomor}'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${x.nama}',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.colors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  '${x.type} - ${x.ayat} ayat',
                  style: TextStyle(fontSize: 12, color: context.colors.muted),
                ),
              ],
            ),
          ),
          Text(
            '${x.asma}',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.colors.ink),
          ),
          if (loaded)
            IconButton(
              tooltip: 'Hentikan',
              onPressed: _stop,
              icon:
                  Icon(Icons.stop_circle_outlined, color: context.colors.muted),
            ),
          IconButton(
            tooltip: loaded && _playing ? 'Jeda' : 'Putar',
            onPressed: () => _toggle(index),
            icon: Icon(
              loaded && _playing
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              color: context.colors.accent,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}
