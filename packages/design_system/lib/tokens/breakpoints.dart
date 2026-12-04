/// Standardized Responsive Breakpoints for Rankearn User & Admin Applications.
class AppBreakpoints {
  AppBreakpoints._();

  /// Upper bound (exclusive) for mobile phone viewports (320px - 639px).
  static const double mobileMax = 640.0;

  /// Upper bound (exclusive) for tablet viewports (640px - 1023px).
  static const double tabletMax = 1024.0;

  /// Minimum width (inclusive) for desktop layouts (1024px+).
  static const double desktopMin = 1024.0;

  /// Minimum width (inclusive) for wide/ultrawide desktop layouts (1440px+).
  static const double wideDesktopMin = 1440.0;

  /// Maximum content width for User App on ultrawide monitors (1920px+).
  static const double userContentMaxWidth = 1320.0;

  /// Maximum content width for Admin App on ultrawide monitors (1920px+).
  static const double adminContentMaxWidth = 1440.0;

  static bool isMobile(double width) => width < mobileMax;
  static bool isTablet(double width) => width >= mobileMax && width < tabletMax;
  static bool isDesktop(double width) => width >= desktopMin;
  static bool isWideDesktop(double width) => width >= wideDesktopMin;
}
