import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hijriyah_indonesia/hijriyah_indonesia.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/core/constants/constants.dart';
import 'package:monggo_sholat/core/database/db.dart';
import 'package:monggo_sholat/core/routes/state_route.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/cores/extensions/date_exstension.dart';
import 'package:monggo_sholat/models/doa_list_model.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/views/details_doa_view.dart';
import 'package:monggo_sholat/widgets/ui_kit.dart';

class HomeTab extends StatelessWidget {
  final String? location;
  final PrayerSchedule? schedule;
  final VoidCallback onLocate;
  final VoidCallback onOpenShalat;
  final VoidCallback onOpenDoa;

  const HomeTab({
    super.key,
    required this.location,
    required this.schedule,
    required this.onLocate,
    required this.onOpenShalat,
    required this.onOpenDoa,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _TopBar(location: location, onLocate: onLocate),
            const SizedBox(height: 16),
            AppCard(
              onTap: onOpenDoa,
              child: Row(
                children: [
                  Icon(CupertinoIcons.sun_max, color: context.colors.accent),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Awali harimu dengan doa',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: context.colors.ink),
                    ),
                  ),
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: context.colors.line,
                    child: Icon(Icons.chevron_right,
                        size: 18, color: context.colors.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _TodayCard(schedule: schedule, onTap: onOpenShalat),
            const SizedBox(height: 12),
            const _PrayerTracker(),
            const SizedBox(height: 24),
            SectionTitle('Doa Harian', onSeeAll: onOpenDoa),
            const SizedBox(height: 12),
            const _DailyDoaGrid(),
          ],
        ),
      );
}

class _TopBar extends StatelessWidget {
  final String? location;
  final VoidCallback onLocate;

  const _TopBar({required this.location, required this.onLocate});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on,
                      size: 18, color: context.colors.accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      location ?? 'Memuat lokasi...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: context.colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Perbarui lokasi',
            onPressed: onLocate,
            icon: Icon(Icons.my_location, color: context.colors.ink, size: 22),
          ),
        ],
      );
}

class _TodayCard extends StatelessWidget {
  final PrayerSchedule? schedule;
  final VoidCallback onTap;

  const _TodayCard({required this.schedule, required this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        child: ClockBuilder(
          builder: (context, now) {
            final next = schedule?.next(now);
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${Hijriyah.fromDate(now).toFormat('dd MMMM yyyy')} H',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: context.colors.ink),
                          ),
                          Text(
                            DateFormat('HH:mm').format(now),
                            style: TextStyle(
                                fontSize: 38,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: context.colors.ink),
                          ),
                          if (next != null)
                            Text.rich(
                              TextSpan(
                                text: '${next.kind.label} dalam ',
                                style: TextStyle(
                                    fontSize: 13, color: context.colors.muted),
                                children: [
                                  TextSpan(
                                    text: formatRemaining(next.remaining),
                                    style: TextStyle(
                                        color: context.colors.ink,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Image.asset('assets/images/praying.png', height: 76),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: context.colors.line),
                ),
                Row(
                  children: [
                    for (final kind in PrayerKind.obligatory)
                      Expanded(
                        child: _PrayerColumn(
                          kind: kind,
                          time: schedule?.times[kind],
                          active: next?.kind == kind,
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      );
}

class _PrayerColumn extends StatelessWidget {
  final PrayerKind kind;
  final String? time;
  final bool active;

  const _PrayerColumn(
      {required this.kind, required this.time, required this.active});

  @override
  Widget build(BuildContext context) {
    final color = active ? context.colors.accent : context.colors.ink;
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            kind.label,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500, color: color),
          ),
        ),
        const SizedBox(height: 6),
        Icon(prayerIcon(kind), size: 22, color: color),
        const SizedBox(height: 6),
        Text(time ?? '--:--', style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

/// Lets the user tick off today's prayers. Stored per day on the device.
class _PrayerTracker extends StatefulWidget {
  const _PrayerTracker();

  @override
  State<_PrayerTracker> createState() => _PrayerTrackerState();
}

class _PrayerTrackerState extends State<_PrayerTracker> {
  // Read on every access so the ticks reset when the date changes.
  String get _key => 'tracker_${DateTime.now().toStrip()}';

  void _toggle(PrayerKind kind) {
    final done = (logg.getStringList(_key) ?? []).toSet();
    if (!done.remove(kind.name)) done.add(kind.name);
    setState(() => logg.setStringList(_key, done.toList()));
  }

  @override
  Widget build(BuildContext context) {
    final done = logg.getStringList(_key) ?? [];
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.alarm, size: 20, color: context.colors.ink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Catatan Shalat',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: context.colors.ink),
                ),
              ),
              Text(
                '${done.length}/${PrayerKind.obligatory.length}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.colors.accent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: context.colors.background,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                for (final kind in PrayerKind.obligatory)
                  Expanded(
                    child: Semantics(
                      checked: done.contains(kind.name),
                      child: InkWell(
                        onTap: () => _toggle(kind),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            children: [
                              Icon(
                                done.contains(kind.name)
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: context.colors.accent,
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  kind.label,
                                  style: TextStyle(
                                      fontSize: 12, color: context.colors.ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyDoaGrid extends StatefulWidget {
  const _DailyDoaGrid();

  @override
  State<_DailyDoaGrid> createState() => _DailyDoaGridState();
}

class _DailyDoaGridState extends State<_DailyDoaGrid> {
  static const _icons = [
    CupertinoIcons.moon_zzz,
    CupertinoIcons.sun_max,
    CupertinoIcons.house,
    CupertinoIcons.book,
    CupertinoIcons.heart,
    CupertinoIcons.sparkles,
  ];

  late final Future<List<ListDoaModel>?> _doa = LocalDb.sql.getDoa();

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _doa,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(height: 100, child: LoadingView());
          }
          final items = (snapshot.data ?? []).take(6).toList();
          if (items.isEmpty) {
            return AppCard(
              child: Text('Doa belum tersedia.',
                  style: TextStyle(fontSize: 13, color: context.colors.muted)),
            );
          }
          return GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 92,
            ),
            itemBuilder: (context, i) {
              final doa = items[i];
              return AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => Go.to(DetailDoaView(
                  nama: doa.doa,
                  lafal: doa.ayat,
                  latin: doa.latin,
                  arti: doa.artinya,
                )),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(_icons[i], size: 24, color: context.colors.ink),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        doa.doa ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                            color: context.colors.ink),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
}
