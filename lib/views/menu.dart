import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:monggo_sholat/core/constants/constants.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/toast.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/widgets/app_shell.dart';

class MenuView extends StatefulWidget {
  MenuView({Key? key}) : super(key: key);

  @override
  _MenuViewState createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  List<bool> switchValues = List.generate(6, (_) => false);

  String? city;

  late final HomeViewModel _model;
  late final AppLifecycleListener _lifecycle;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    // onShow, unlike onResume, does not fire when a permission dialog closes.
    _lifecycle = AppLifecycleListener(onShow: _refreshLocation);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (data) {
        _model = data;
        city = logg.getString(CITY);
        data.getDashboard(context);
        _loadOnOpen();
      },
      builder: (context, data, child) => AppShell(
        location: data.prayertime != null && city != null
            ? city
            : data.prayerSchedule?.data?.daerah,
        schedule: PrayerSchedule.from(data.prayerSchedule, data.prayertime),
        reminders: switchValues,
        onReminder: (index, value) =>
            setState(() => switchValues[index] = value),
        onLocate: () => _refreshLocation(askPermission: true, notify: true),
      ),
    );
  }

  /// Shows times for the last known location, then updates to the current one.
  Future<void> _loadOnOpen() async {
    final latitude = logg.getString('latitude');
    final longitude = logg.getString('longitude');
    if (latitude != null && longitude != null) {
      await _model.getTimestamp(context);
      if (!mounted) return;
      await _model.getPrayerTime(latitude, longitude, context);
      if (!mounted) return;
    }
    await _refreshLocation(askPermission: true);
  }

  /// Updates the location and its prayer times in place. With [notify], tells
  /// the user the result; automatic refreshes stay silent.
  Future<void> _refreshLocation({
    bool askPermission = false,
    bool notify = false,
  }) async {
    if (_locating) return;
    _locating = true;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && askPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (notify && mounted) toast(context, 'Izin lokasi ditolak');
        return;
      }
      // Requesting a position can open a system dialog when GPS is off.
      if (!notify && !await Geolocator.isLocationServiceEnabled()) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final latitude = position.latitude.toString();
      final longitude = position.longitude.toString();
      await logg.setString('latitude', latitude);
      await logg.setString('longitude', longitude);

      if (!mounted) return;
      await _model.getTimestamp(context);
      if (!mounted) return;
      await _model.getPrayerTime(latitude, longitude, context);
      await _updateCity(position, notify: notify);
    } catch (e) {
      debugPrint('Location refresh failed: $e');
      if (notify && mounted) toast(context, 'Gagal memperbarui lokasi');
    } finally {
      _locating = false;
    }
  }

  Future<void> _updateCity(Position position, {required bool notify}) async {
    final placemarks = await Geocoding().placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isEmpty) return;
    final place = placemarks.first;
    final name = [
      place.subLocality,
      place.locality?.split('Kecamatan').last,
    ].map((part) => part?.trim() ?? '').where((p) => p.isNotEmpty).join(', ');
    if (name.isEmpty) return;

    await logg.setString(CITY, name);
    if (!mounted) return;
    setState(() => city = name);
    if (notify) toast(context, place.street ?? name);
  }
}
