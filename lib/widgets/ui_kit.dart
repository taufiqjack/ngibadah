import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';

IconData prayerIcon(PrayerKind kind) => switch (kind) {
      PrayerKind.imsak => CupertinoIcons.moon_stars,
      PrayerKind.subuh => CupertinoIcons.sun_haze,
      PrayerKind.terbit => CupertinoIcons.sunrise,
      PrayerKind.dhuha => CupertinoIcons.sun_min,
      PrayerKind.dzuhur => CupertinoIcons.sun_max,
      PrayerKind.ashar => CupertinoIcons.cloud_sun,
      PrayerKind.maghrib => CupertinoIcons.sunset,
      PrayerKind.isya => CupertinoIcons.moon,
    };

/// White rounded context.colors.background used for every block of content.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      );
}

/// Section title with an optional context.colors.accent "see all" pill.
class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionTitle(this.title, {super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: context.colors.ink),
            ),
          ),
          if (onSeeAll != null)
            Material(
              color: brand,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSeeAll,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    'Lihat Semua',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: white),
                  ),
                ),
              ),
            ),
        ],
      );
}

/// Large heading at the top of the list tabs.
class PageHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const PageHeading({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: context.colors.ink),
            ),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(fontSize: 13, color: context.colors.muted)),
          ],
        ),
      );
}

/// Soft context.colors.accent badge holding an item number.
class NumberBadge extends StatelessWidget {
  final String number;

  const NumberBadge(this.number, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        padding: const EdgeInsets.all(5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: context.colors.soft,
            borderRadius: BorderRadius.circular(12)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            number,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: context.colors.accent),
          ),
        ),
      );
}

/// Lime banner at the top of the reading pages.
class GradientBanner extends StatelessWidget {
  final String title;
  final List<String> lines;

  const GradientBanner({super.key, required this.title, this.lines = const []});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: MosqueBackdrop(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: white),
                ),
                for (final text in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Lime gradient with a faint mosque skyline along the bottom edge.
class MosqueBackdrop extends StatelessWidget {
  final Widget child;

  const MosqueBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [brand, brandDeep],
          ),
        ),
        child: CustomPaint(painter: _SkylinePainter(), child: child),
      );
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final base = size.height;
    final unit = size.width / 10;

    void dome(double cx, double radius, double wall) {
      final top = base - wall;
      path
        ..moveTo(cx - radius, base)
        ..lineTo(cx - radius, top)
        ..cubicTo(cx - radius * 1.2, top - radius * .8, cx - radius * .3,
            top - radius, cx, top - radius * 1.5)
        ..cubicTo(cx + radius * .3, top - radius, cx + radius * 1.2,
            top - radius * .8, cx + radius, top)
        ..lineTo(cx + radius, base)
        ..close();
    }

    void minaret(double cx, double height) {
      final half = unit * .13;
      path
        ..moveTo(cx - half, base)
        ..lineTo(cx - half, base - height)
        ..lineTo(cx, base - height - unit * .6)
        ..lineTo(cx + half, base - height)
        ..lineTo(cx + half, base)
        ..close();
    }

    dome(unit * 5, unit * 1.3, unit * .9);
    dome(unit * 2.4, unit * .8, unit * .7);
    dome(unit * 7.6, unit * .8, unit * .7);
    dome(unit * .5, unit * .6, unit * .5);
    dome(unit * 9.5, unit * .6, unit * .5);
    minaret(unit * 3.45, unit * 2.2);
    minaret(unit * 6.55, unit * 2.2);
    minaret(unit * 1.3, unit * 1.7);
    minaret(unit * 8.7, unit * 1.7);

    canvas.drawPath(path, Paint()..color = white.withValues(alpha: .13));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Rebuilds its subtree every second with the current time.
class ClockBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, DateTime now) builder;

  const ClockBuilder({super.key, required this.builder});

  @override
  State<ClockBuilder> createState() => _ClockBuilderState();
}

class _ClockBuilderState extends State<ClockBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      Center(child: CircularProgressIndicator(color: context.colors.accent));
}

/// Shown when a list has nothing stored on the device yet.
class EmptyView extends StatelessWidget {
  final VoidCallback onRetry;

  const EmptyView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.tray, size: 40, color: context.colors.muted),
            const SizedBox(height: 12),
            Text('Data belum tersedia.',
                style: TextStyle(fontSize: 14, color: context.colors.muted)),
            TextButton(onPressed: onRetry, child: const Text('Muat ulang')),
          ],
        ),
      );
}

String formatRemaining(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}
