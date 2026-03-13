import 'package:flutter/material.dart';

class Responsive {
  static const double _mobileMax = 600;
  static const double _tabletMax = 900;

  static bool isMobile(BuildContext ctx) => MediaQuery.of(ctx).size.width < _mobileMax;
  static bool isTablet(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    return w >= _mobileMax && w < _tabletMax;
  }
  static bool isDesktop(BuildContext ctx) => MediaQuery.of(ctx).size.width >= _tabletMax;
  static bool isWide(BuildContext ctx) => MediaQuery.of(ctx).size.width >= _mobileMax;
  static double w(BuildContext ctx) => MediaQuery.of(ctx).size.width;
  static double h(BuildContext ctx) => MediaQuery.of(ctx).size.height;

  static int gridCols(BuildContext ctx, {int mobile = 2, int tablet = 3, int desktop = 4}) {
    if (isMobile(ctx)) return mobile;
    if (isTablet(ctx)) return tablet;
    return desktop;
  }

  static double pad(BuildContext ctx) => isMobile(ctx) ? 16.0 : 24.0;
  static bool useSideNav(BuildContext ctx) => MediaQuery.of(ctx).size.width >= _mobileMax;
}
