import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/database/db.dart';
import 'package:monggo_sholat/core/routes/state_route.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/models/doa_list_model.dart';
import 'package:monggo_sholat/views/details_doa_view.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class DoaView extends StatefulWidget {
  DoaView({Key? key}) : super(key: key);

  @override
  State<DoaView> createState() => _DoaViewState();
}

class _DoaViewState extends State<DoaView> {
  @override
  void initState() {
    super.initState();
    getDoaLocal();
  }

  List<ListDoaModel> doaList = [];
  bool _loading = true;

  getDoaLocal() async {
    LocalDb.sql.getDoa().then((value) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        doaList.clear();
        for (var data in value!) {
          doaList.add(ListDoaModel(
            id: data.id,
            doa: data.doa,
            ayat: data.ayat,
            latin: data.latin,
            artinya: data.artinya,
          ));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeading(
                title: 'Doa Harian',
                subtitle: 'Doa untuk aktivitas sehari-hari'),
            Expanded(
              child: _loading
                  ? const LoadingView()
                  : doaList.isEmpty
                      ? EmptyView(onRetry: getDoaLocal)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: doaList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) => _item(doaList[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(ListDoaModel doa) => AppCard(
        onTap: () => Go.to(DetailDoaView(
          nama: doa.doa,
          lafal: doa.ayat,
          latin: doa.latin,
          arti: doa.artinya,
        )),
        child: Row(
          children: [
            NumberBadge('${doa.id}'),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${doa.doa}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.colors.ink),
              ),
            ),
            Icon(Icons.chevron_right, color: context.colors.muted),
          ],
        ),
      );
}
