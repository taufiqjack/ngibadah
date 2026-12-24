import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/database/db.dart';
import 'package:monggo_sholat/core/routes/state_route.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/models/list_hadis_model.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/views/read_hadis.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class HadishPage extends StatefulWidget {
  HadishPage({Key? key}) : super(key: key);

  @override
  _HadishPageState createState() => _HadishPageState();
}

class _HadishPageState extends State<HadishPage> {
  List<HadisLocalModel> hadis = [];
  bool _loading = true;

  /// Shows the stored list right away, then replaces it with the API's.
  Future<void> _load(HomeViewModel model) async {
    if (hadis.isEmpty) {
      setState(() => _loading = true);
      final stored = await LocalDb.sql.getHadisLocal();
      if (!mounted) return;
      if (stored != null && stored.isNotEmpty) {
        setState(() {
          hadis = stored;
          _loading = false;
        });
      }
    }
    await model.getHadis(context);
    if (!mounted) return;
    setState(() {
      hadis = model.hadis ?? hadis;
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
                  title: 'Al-Hadis', subtitle: 'Kumpulan hadis para perawi'),
              Expanded(
                child: _loading
                    ? const LoadingView()
                    : hadis.isEmpty
                        ? EmptyView(onRetry: () => _load(data))
                        : RefreshIndicator(
                            onRefresh: () => _load(data),
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: hadis.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) => _item(index),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int index) {
    final x = hadis[index];
    return AppCard(
      onTap: () => Go.to(
          DetailHadis(hadis: '${x.name}', i: '${x.id}', id: '${index + 1}')),
      child: Row(
        children: [
          NumberBadge('${index + 1}'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${x.name}',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.colors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  '${x.available} hadis tersedia',
                  style: TextStyle(fontSize: 12, color: context.colors.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.colors.muted),
        ],
      ),
    );
  }
}
