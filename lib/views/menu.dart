// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:monggo_sholat/core/constants/constants.dart';
import 'package:monggo_sholat/core/viewmodel/home_viewmodel.dart';
import 'package:monggo_sholat/cores/component/toast.dart';
import 'package:monggo_sholat/models/prayer_schedule.dart';
import 'package:monggo_sholat/views/base_view.dart';
import 'package:monggo_sholat/widgets/app_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator_platform_interface/src/enums/location_accuracy.dart'
    as geo;

class MenuView extends StatefulWidget {
  MenuView({Key? key}) : super(key: key);

  @override
  _MenuViewState createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  List<bool> switchValues = List.generate(6, (_) => false);

  String? city;
  String? latitude;
  String? longitude;

  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (data) {
        city = logg.getString(CITY);
        latitude = '${logg.getString('latitude')}';
        longitude = '${logg.getString('longitude')}';

        data.getDashboard(context);
        data.getPrayerTime(latitude!, longitude!, context);
      },
      builder: (context, data, child) => AppShell(
        location: data.prayertime != null && city != null
            ? city
            : data.prayerSchedule?.data?.daerah,
        schedule: PrayerSchedule.from(data.prayerSchedule, data.prayertime),
        reminders: switchValues,
        onReminder: (index, value) =>
            setState(() => switchValues[index] = value),
        onLocate: () {
          clearCity();
          getGeoLocation(data, context);
          data.getTimestamp(context);
        },
      ),
    );
  }

  clearCity() async {
    logg.remove(CITY);
  }

  getGeoLocation(HomeViewModel get, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Position? position;
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return toast(context, 'Location permissions are denied');
      }
    }
    position = await Geolocator.getCurrentPosition(
        desiredAccuracy: geo.LocationAccuracy.high);
    prefs.setString('latitude', position.latitude.toString());
    prefs.setString('longitude', position.longitude.toString());

    get.getPrayerTime(latitude!, longitude!, context);
    try {
      List<Placemark> placemarks = await Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      print(placemarks[0]);
      logg.setString(
          CITY,
          placemarks[0].locality.toString().isEmpty
              ? placemarks[0].subLocality.toString()
              : placemarks[0].subLocality.toString() +
                  ', ${placemarks[0].locality.toString().split('Kecamatan').last}');

      toast(
        context,
        '${placemarks[0].street}',
      );
    } catch (err) {}

    Future.delayed(
      Duration(milliseconds: 500),
      () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MenuView()),
          (Route<dynamic> route) => false),
    );
  }
}
