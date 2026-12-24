import 'package:curved_progress_bar/curved_progress_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';

class CommonCircularProgress extends StatelessWidget {
  const CommonCircularProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CurvedCircularProgressIndicator(
        animationDuration: Duration(seconds: 2),
        backgroundColor: Colors.white,
        color: brand,
        strokeWidth: 6,
      ),
    );
  }
}
