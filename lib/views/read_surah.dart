import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/view_state.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/models/read_surah_model.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class ReadSurah extends StatefulWidget {
  final String? arti;
  final int index;

  ReadSurah({this.arti, required this.index});

  @override
  _ReadSurahState createState() => _ReadSurahState();
}

class _ReadSurahState extends State<ReadSurah> {
  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (data) {
        data.getDetailSurah(widget.index, context);
      },
      builder: (context, data, child) {
        final surah = data.surahDetail;
        return Scaffold(
          appBar: AppBar(title: Text(surah?.name ?? '')),
          body: surah == null
              ? data.state == ViewState.busy
                  ? const LoadingView()
                  : EmptyView(
                      onRetry: () => data.getDetailSurah(widget.index, context))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: surah.ayahs!.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      i == 0 ? _header(surah) : _ayah(surah.ayahs![i - 1]),
                ),
        );
      },
    );
  }

  Widget _header(ReadSurahModel surah) => Column(
        children: [
          GradientBanner(
            title: '${surah.name}',
            lines: [
              if (widget.arti != null) widget.arti!,
              '${surah.revelation} - ${surah.numberOfAyahs} ayat',
            ],
          ),
          if (surah.bismillah != null)
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 4),
              child: Text(
                '${surah.bismillah!.arab}',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 24, color: context.colors.ink),
              ),
            ),
        ],
      );

  Widget _ayah(Ayahs ayah) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NumberBadge('${ayah.number!.inSurah}'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Text(
                '${ayah.arab}',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontSize: 24, height: 2, color: context.colors.ink),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${ayah.translation}',
              style: TextStyle(
                  fontSize: 14, height: 1.5, color: context.colors.ink),
            ),
          ],
        ),
      );
}
