import 'package:flutter/material.dart';

class ResponsiveUtils {
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  static bool isLargeDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopBreakpoint;

  static double getScreenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double getScreenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    double screenWidth = getScreenWidth(context);
    if (isMobile(context)) {
      return baseSize * 0.85;
    } else if (isTablet(context)) {
      return baseSize * 0.95;
    } else if (isLargeDesktop(context)) {
      return baseSize * 1.1;
    }
    return baseSize;
  }

  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16.0);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24.0);
    } else if (isLargeDesktop(context)) {
      return const EdgeInsets.all(48.0);
    }
    return const EdgeInsets.all(32.0);
  }

  static double getResponsiveSpacing(BuildContext context) {
    if (isMobile(context)) {
      return 8.0;
    } else if (isTablet(context)) {
      return 12.0;
    } else if (isLargeDesktop(context)) {
      return 20.0;
    }
    return 16.0;
  }

  static int getResponsiveGridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) {
      return 1;
    } else if (isTablet(context)) {
      return 2;
    } else if (isLargeDesktop(context)) {
      return 4;
    }
    return 3;
  }

  static double getMaxContentWidth(BuildContext context) {
    if (isMobile(context)) {
      return double.infinity;
    } else if (isTablet(context)) {
      return 800.0;
    } else if (isLargeDesktop(context)) {
      return 1400.0;
    }
    return 1200.0;
  }

  static Widget responsiveContainer({
    required BuildContext context,
    required Widget child,
    EdgeInsets? padding,
  }) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: getMaxContentWidth(context)),
      padding: padding ?? getResponsivePadding(context),
      child: child,
    );
  }

  static Widget responsiveCenter({
    required BuildContext context,
    required Widget child,
    EdgeInsets? padding,
  }) {
    if (isMobile(context)) {
      return Padding(
        padding: padding ?? getResponsivePadding(context),
        child: child,
      );
    }

    return Center(
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: getMaxContentWidth(context)),
        padding: padding ?? getResponsivePadding(context),
        child: child,
      ),
    );
  }

  static double getResponsiveCardWidth(BuildContext context) {
    if (isMobile(context)) {
      return double.infinity;
    } else if (isTablet(context)) {
      return 600.0;
    }
    return 800.0;
  }

  static double getResponsiveModalWidth(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (isMobile(context)) {
      return screenWidth * 0.95;
    } else if (isTablet(context)) {
      return 500.0;
    }
    return 600.0;
  }
}
