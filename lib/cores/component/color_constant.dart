import 'package:material_ui/material_ui.dart';

const Color white = Color(0xFFFFFFFF);
const Color whiteTwo = Color(0xFFFAFAFA);
const Color black = Color(0xFF000000);
const Color blackNavy = Color(0xFF0C1A30);
const Color blackTwo = Color(0xFF111111);
const Color blackThree = Color(0xFF161616);
const Color grey = Color(0xFFD3D3D3);
const Color greyLight = Color(0xFFEFEFEF);
const Color greyLightTwo = Color(0xFFA4A4A4);
const Color greyLightThree = Color(0xFFE9FFE9);
const Color greyLightFour = Color(0xFFDDDDDD);
const Color greyLightFive = Color(0xFFEDEDED);
const Color greyLightSix = Color(0xFFB2B2B2);
const Color greyLightSeven = Color(0xFFA5A5A5);
const Color greyLightEight = Color(0xFF777777);
const Color greyLightNine = Color(0xFFCFCFCF);
const Color greyTwo = Color(0xFF838589);
const Color greyThree = Color(0xFFC4C5C4);
const Color greyFour = Color(0xFFD9D9D9);
const Color greyFive = Color(0xFF545454);
const Color greySix = Color(0xFF787878);
const Color greySeven = Color(0xFF858389);
const Color greyEight = Color(0xFF8391A1);
const Color greyNine = Color(0xFFEAEAEA);
const Color greyTen = Color(0xFF828282);
const Color red = Color(0xFFE50102);
const Color redThree = Color(0xFFE10102);
const Color blueTosca = Color(0xFF00868F);
const Color yellow = Color(0xFFFFD700);
const Color yellowTwo = Color(0xFFFFE17D);
const Color yellowDark = Color(0xFF8C5E09);
const Color green = Color(0xFF23C123);
const Color greeTwo = Color(0xFF008000);
const Color greenLight = Color(0xFF008000);
const Color greenLightTwo = Color(0xFFCFFFCF);
const Color greenLightThree = Color(0xFFE9FFE9);
const Color purple = Color(0xFF800080);
const Color redTwo = Color(0xFFFF0000);
const Color orange = Color(0xFFFFA500);
const Color orangeTwo = Color(0xFF93681A);
const Color blue = Color(0xFF3669C9);
const Color transparent = Colors.transparent;

/// Brand identity. Used as a fill behind white text in both themes.
const Color brand = Color(0xFF477C68);
const Color brandDeep = Color(0xFF35604F);

/// Theme-dependent colors. Read them with `context.colors`.
class AppColors {
  final Color background;
  final Color card;

  /// Brand-colored text and icons, lightened in dark mode for contrast.
  final Color accent;

  /// Tinted fill for badges and inactive pills.
  final Color soft;
  final Color ink;
  final Color muted;
  final Color line;

  const AppColors._({
    required this.background,
    required this.card,
    required this.accent,
    required this.soft,
    required this.ink,
    required this.muted,
    required this.line,
  });

  static const light = AppColors._(
    background: Color(0xFFF6F7F2),
    card: Color(0xFFFFFFFF),
    accent: brand,
    soft: Color(0xFFE6EFEA),
    ink: Color(0xFF19382E),
    muted: Color(0xFF66776F),
    line: Color(0xFFE2E7E0),
  );

  static const dark = AppColors._(
    background: Color(0xFF19382E),
    card: Color(0xFF23483C),
    accent: Color(0xFF9FD0BC),
    soft: Color(0xFF2F5A4B),
    ink: Color(0xFFF6F7F2),
    muted: Color(0xFFAFC4BB),
    line: Color(0xFF38604F),
  );
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;
}
