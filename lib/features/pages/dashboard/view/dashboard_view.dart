import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:monggo_sholat/cores/bloc/cubit/prayer_cubit/prayer_cubit.dart';
import 'package:monggo_sholat/cores/bloc/cubit/prayer_location_cubit/prayer_location_cubit.dart';
import 'package:monggo_sholat/features/pages/dashboard/controller/dashboard_controller.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/widgets/app_shell.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  Widget build(BuildContext context, DashboardController controller) {
    final city = context.watch<PrayerCubit>().state.when(
          initial: () => null,
          error: (_) => null,
          success: (prayer) => prayer,
        );
    final located = context.watch<PrayerLocationCubit>().state.when(
          initial: () => null,
          error: (_) => null,
          success: (prayertime) => prayertime,
        );
    // The controller stores a missing city as the string "null".
    final hasCity = controller.city.isNotEmpty && controller.city != 'null';

    return AppShell(
      location:
          located != null && hasCity ? controller.city : city?.data?.daerah,
      schedule: PrayerSchedule.from(city, located),
      reminders: controller.switchValues,
      onReminder: controller.onSwitch,
      onLocate: controller.onBtnSeacrhLoc,
    );
  }

  @override
  State<StatefulWidget> createState() => DashboardController();
}
