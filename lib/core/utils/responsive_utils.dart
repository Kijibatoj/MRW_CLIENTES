import 'package:flutter/material.dart';

class ResponsiveUtils {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  static double getScreenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double getScreenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    double screenWidth = getScreenWidth(context);
    if (screenWidth < 600) {
      return baseSize * 0.8;
    } else if (screenWidth < 1200) {
      return baseSize * 0.9;
    }
    return baseSize;
  }

  static EdgeInsets getResponsivePadding(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (screenWidth < 600) {
      return const EdgeInsets.all(16.0);
    } else if (screenWidth < 1200) {
      return const EdgeInsets.all(24.0);
    }
    return const EdgeInsets.all(32.0);
  }

  static double getResponsiveSpacing(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (screenWidth < 600) {
      return 8.0;
    } else if (screenWidth < 1200) {
      return 12.0;
    }
    return 16.0;
  }

  static int getResponsiveGridCrossAxisCount(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (screenWidth < 600) {
      return 1;
    } else if (screenWidth < 1200) {
      return 2;
    }
    return 3;
  }
}
