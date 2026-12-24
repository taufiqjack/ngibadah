import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monggo_sholat/cores/component/color_constant.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/views/doa_view.dart';
import 'package:monggo_sholat/views/hadish.dart';
import 'package:monggo_sholat/views/quran.dart';
import 'package:monggo_sholat/widgets/home_tab.dart';
import 'package:monggo_sholat/widgets/shalat_tab.dart';

/// Main screen: five tabs behind a bottom navigation bar.
class AppShell extends StatefulWidget {
  /// Null while loading.
  final String? location;
  final PrayerSchedule? schedule;
  final List<bool> reminders;
  final void Function(int index, bool value) onReminder;
  final VoidCallback onLocate;

  const AppShell({
    super.key,
    required this.location,
    required this.schedule,
    required this.reminders,
    required this.onReminder,
    required this.onLocate,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _shalat = 1;
  static const _doa = 3;

  int _index = 0;

  // Tabs are built on first visit, then kept alive by the IndexedStack.
  final Set<int> _visited = {0};

  void _open(int index) => setState(() {
        _index = index;
        _visited.add(index);
      });

  Widget _tab(int index) => switch (index) {
        0 => HomeTab(
            location: widget.location,
            schedule: widget.schedule,
            onLocate: widget.onLocate,
            onOpenShalat: () => _open(_shalat),
            onOpenDoa: () => _open(_doa),
          ),
        _shalat => ShalatTab(
            location: widget.location,
            schedule: widget.schedule,
            reminders: widget.reminders,
            onReminder: widget.onReminder,
          ),
        2 => Quran(),
        _doa => DoaView(),
        _ => HadishPage(),
      };

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _open(0);
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // The Shalat header is brand-colored in both themes.
          value: _index == _shalat ||
                  Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: context.colors.background,
            body: IndexedStack(
              index: _index,
              children: [
                for (var i = 0; i < 5; i++)
                  // Pauses animations in hidden tabs.
                  TickerMode(
                    enabled: i == _index,
                    child: _visited.contains(i) ? _tab(i) : const SizedBox(),
                  ),
              ],
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.colors.line)),
              ),
              child: BottomNavigationBar(
                currentIndex: _index,
                onTap: _open,
                type: BottomNavigationBarType.fixed,
                backgroundColor: context.colors.card,
                elevation: 0,
                selectedItemColor: context.colors.accent,
                unselectedItemColor: context.colors.ink,
                selectedFontSize: 12,
                unselectedFontSize: 12,
                items: const [
                  BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.house), label: 'Beranda'),
                  BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.alarm), label: 'Shalat'),
                  BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.book), label: "Al-Qur'an"),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.volunteer_activism_outlined),
                      label: 'Doa'),
                  BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.collections), label: 'Hadis'),
                ],
              ),
            ),
          ),
        ),
      );
}
