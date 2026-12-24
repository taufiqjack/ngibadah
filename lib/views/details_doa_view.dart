import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class DetailDoaView extends StatefulWidget {
  final String? nama;
  final String? lafal;
  final String? latin;
  final String? arti;
  DetailDoaView({
    Key? key,
    this.nama,
    this.latin,
    this.lafal,
    this.arti,
  }) : super(key: key);

  @override
  State<DetailDoaView> createState() => DetailDoaViewState();
}

class DetailDoaViewState extends State<DetailDoaView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Doa')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          GradientBanner(title: '${widget.nama}'),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${widget.lafal}',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                      fontSize: 24, height: 2, color: context.colors.ink),
                ),
                const SizedBox(height: 16),
                Text(
                  '${widget.latin}',
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                      color: context.colors.accent),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: context.colors.line),
                ),
                Text('Artinya',
                    style:
                        TextStyle(fontSize: 12, color: context.colors.muted)),
                const SizedBox(height: 4),
                Text(
                  '${widget.arti}',
                  style: TextStyle(
                      fontSize: 14, height: 1.5, color: context.colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
