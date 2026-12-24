import 'package:easy_localization/easy_localization.dart';
import 'package:hijriyah_indonesia/hijriyah_indonesia.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/cores/extensions/date_exstension.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class ShalatTab extends StatelessWidget {
  /// Prayers that have a reminder switch, in the order of [reminders].
  static const reminderKinds = [PrayerKind.imsak, ...PrayerKind.obligatory];

  final String? location;
  final PrayerSchedule? schedule;
  final List<bool> reminders;
  final void Function(int index, bool value) onReminder;

  const ShalatTab({
    super.key,
    required this.location,
    required this.schedule,
    required this.reminders,
    required this.onReminder,
  });

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.zero,
        children: [
          ClockBuilder(builder: _header),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: schedule == null
                ? const SizedBox(height: 200, child: LoadingView())
                : _table(context, schedule!),
          ),
        ],
      );

  Widget _header(BuildContext context, DateTime now) {
    final next = schedule?.next(now);
    return Stack(
      children: [
        // The date card overlaps the lower edge of the gradient.
        Positioned.fill(
          bottom: 36,
          child: MosqueBackdrop(child: const SizedBox.expand()),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
              16, MediaQuery.paddingOf(context).top + 32, 16, 0),
          child: Column(
            children: [
              Text(
                location ?? 'Memuat lokasi...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: white),
              ),
              Text(
                DateFormat('HH:mm').format(now),
                style: const TextStyle(
                    fontSize: 60,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: white),
              ),
              Text(
                next == null
                    ? ''
                    : '${next.kind.label} dalam ${formatRemaining(next.remaining)}',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: white),
              ),
              const SizedBox(height: 44),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        color: black.withValues(alpha: .05)),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      now.toDaysIndonesiaFormat(),
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: context.colors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Hijriyah.fromDate(now).toFormat('dd MMMM yyyy')} H',
                      style:
                          TextStyle(fontSize: 13, color: context.colors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _table(BuildContext context, PrayerSchedule schedule) => AppCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text('Shalat',
                      style:
                          TextStyle(fontSize: 14, color: context.colors.muted)),
                ),
                Expanded(
                  flex: 3,
                  child: Text('Waktu',
                      style:
                          TextStyle(fontSize: 14, color: context.colors.muted)),
                ),
                SizedBox(width: 92),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: context.colors.line),
            for (final entry in schedule.times.entries)
              _row(context, entry.key, entry.value),
          ],
        ),
      );

  Widget _row(BuildContext context, PrayerKind kind, String time) {
    final reminder = reminderKinds.indexOf(kind);
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Icon(prayerIcon(kind), size: 21, color: context.colors.ink),
                const SizedBox(width: 8),
                Text(
                  kind.label,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: context.colors.ink),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(time,
                style: TextStyle(fontSize: 14, color: context.colors.ink)),
          ),
          SizedBox(
            width: 92,
            child: reminder < 0
                ? null
                : _ReminderPill(
                    active: reminders[reminder],
                    onChanged: (value) => onReminder(reminder, value),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReminderPill extends StatelessWidget {
  final bool active;
  final ValueChanged<bool> onChanged;

  const _ReminderPill({required this.active, required this.onChanged});

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: active,
        child: Material(
          color: active ? brand : context.colors.soft,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(!active),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                active ? 'Aktif' : 'Ingatkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? white : context.colors.accent),
              ),
            ),
          ),
        ),
      );
}
