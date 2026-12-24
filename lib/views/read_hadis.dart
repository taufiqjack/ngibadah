import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/view_state.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class DetailHadis extends StatefulWidget {
  final String hadis;
  final String i;
  final String id;
  DetailHadis({
    required this.hadis,
    required this.i,
    required this.id,
  });

  @override
  DetailHadisState createState() => DetailHadisState();
}

class DetailHadisState extends State<DetailHadis> {
  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (data) {
        data.getHadisDetail(context, widget.i);
      },
      builder: (context, data, child) {
        final detail = data.hadisDetail?.data;
        return Scaffold(
          appBar: AppBar(title: Text(widget.hadis)),
          body: detail == null
              ? data.state == ViewState.busy
                  ? const LoadingView()
                  : EmptyView(
                      onRetry: () => data.getHadisDetail(context, widget.i))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: detail.hadiths!.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return GradientBanner(
                        title: '${detail.name}',
                        lines: ['${detail.hadiths!.length} dari ${detail.available} hadis'],
                      );
                    }
                    final hadis = detail.hadiths![i - 1];
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NumberBadge('${hadis.number}'),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              '${hadis.arab}',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                  fontSize: 20,
                                  height: 1.9,
                                  color: context.colors.ink),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${hadis.id}',
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: context.colors.ink),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
