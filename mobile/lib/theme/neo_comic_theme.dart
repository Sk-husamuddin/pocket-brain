import 'package:flutter/material.dart';

/// Neo-Comic Playbook Theme Extension
/// 
/// Contains all design tokens from the Neo-Comic Playbook design system:
/// - Colors (cream canvas, ink-black outlines, candy palette)
/// - Typography (Bricolage Grotesque for headings, Plus Jakarta Sans for body)
/// - Radii (sm=4, DEFAULT=8, md=12, lg=16, xl=24, full=9999)
/// - Hard shadows (no blur, offset only)
/// - Spacing (8px grid with 4px half-step)

class NeoComicTheme extends ThemeExtension<NeoComicTheme> {
  // MARK: - Colors
  
  // Base colors
  final Color canvasCream = const Color(0xFFFFFDF5);
  final Color canvasTint = const Color(0xFFF4F0EA);
  final Color inkBlack = const Color(0xFF1E1B4B);
  
  // Candy palette
  final Color electricLime = const Color(0xFF10E896);
  final Color electricViolet = const Color(0xFFA855F7);
  final Color sunnyMarigold = const Color(0xFFFBBF24);
  final Color bubblegumPink = const Color(0xFFFF5C8D);
  final Color skyPop = const Color(0xFF38BDF8);
  
  // Material 3 semantic colors (mapped from design tokens)
  final Color primary = const Color(0xFF10E896);
  final Color onPrimary = const Color(0xFFFFFFFF);
  final Color primaryContainer = const Color(0xFF10E896);
  final Color onPrimaryContainer = const Color(0xFF00633D);
  
  final Color secondary = const Color(0xFFA855F7);
  final Color onSecondary = const Color(0xFFFFFFFF);
  final Color secondaryContainer = const Color(0xFF9C48EA);
  final Color onSecondaryContainer = const Color(0xFFFFFBFF);
  
  final Color tertiary = const Color(0xFFFF5C8D);
  final Color onTertiary = const Color(0xFFFFFFFF);
  final Color tertiaryContainer = const Color(0xFFFFB9C7);
  final Color onTertiaryContainer = const Color(0xFFA7134D);
  
  final Color error = const Color(0xFFBA1A1A);
  final Color onError = const Color(0xFFFFFFFF);
  final Color errorContainer = const Color(0xFFFFDAD6);
  final Color onErrorContainer = const Color(0xFF93000A);
  
  // Surface colors
  final Color surface = const Color(0xFFFCF8FF);
  final Color surfaceDim = const Color(0xFFDAD6FF);
  final Color surfaceBright = const Color(0xFFFCF8FF);
  final Color surfaceContainerLowest = const Color(0xFFFFFFFF);
  final Color surfaceContainerLow = const Color(0xFFF6F2FF);
  final Color surfaceContainer = const Color(0xFFEFEBFF);
  final Color surfaceContainerHigh = const Color(0xFFE9E5FF);
  final Color surfaceContainerHighest = const Color(0xFFE3DFFF);
  final Color onSurface = const Color(0xFF181445);
  final Color onSurfaceVariant = const Color(0xFF3B4A40);
  
  final Color outline = const Color(0xFF6B7B6F);
  final Color outlineVariant = const Color(0xFFBACBBD);
  
  // MARK: - Typography
  
  static const String _headingFont = 'BricolageGrotesque';
  static const String _bodyFont = 'PlusJakartaSans';
  
  // Display styles
  final TextStyle displayHero = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 44,
    fontWeight: FontWeight.w800,
    height: 52/44,
    letterSpacing: -0.03,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle displayHeroMobile = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 42/34,
    letterSpacing: -0.02,
    color: Color(0xFF1E1B4B),
  );
  
  // Headline styles
  final TextStyle headlineXl = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 38/32,
    letterSpacing: -0.02,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle headlineLg = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30/24,
    letterSpacing: -0.01,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle headlineMd = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26/20,
    letterSpacing: 0,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle headlineSm = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 22/16,
    letterSpacing: 0.01,
    color: Color(0xFF1E1B4B),
  );
  
  // Body styles
  final TextStyle bodyLg = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24/16,
    color: Color(0xFF181445),
  );
  
  final TextStyle bodyMd = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20/14,
    color: Color(0xFF181445),
  );
  
  final TextStyle bodySm = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16/12,
    color: Color(0xFF3B4A40),
  );
  
  // Label styles
  final TextStyle labelLg = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: 18/14,
    letterSpacing: 0.02,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle labelMd = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    height: 16/12,
    letterSpacing: 0.03,
    color: Color(0xFF1E1B4B),
  );
  
  final TextStyle labelSm = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 10,
    fontWeight: FontWeight.w800,
    height: 14/10,
    letterSpacing: 0.05,
    color: Color(0xFF1E1B4B),
  );
  
  // MARK: - Radii
  
  static const double radiusSm = 4.0;
  static const double radiusDefault = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;
  
  BorderRadius get borderRadiusSm => BorderRadius.circular(radiusSm);
  BorderRadius get borderRadiusDefault => BorderRadius.circular(radiusDefault);
  BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);
  BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);
  BorderRadius get borderRadiusXl => BorderRadius.circular(radiusXl);
  BorderRadius get borderRadiusFull => BorderRadius.circular(radiusFull);
  
  // MARK: - Hard Shadows (No Blur)
  
  /// Elevation 0: Flat / Canvas - Zero shadow, 2.5px solid ink border
  static const List<BoxShadow> elevation0 = [];
  
  /// Elevation 1: Resting Interactive / Cards - 3px 3px 0px inkBlack
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0xFF1E1B4B),
      offset: Offset(3, 3),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
  
  /// Elevation 2: Raised / Promoted Buttons - 4px 4px 0px inkBlack
  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0xFF1E1B4B),
      offset: Offset(4, 4),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
  
  /// Elevation 3: Floating Modals & Capture Dock - 6px 6px 0px inkBlack
  static const List<BoxShadow> elevation3 = [
    BoxShadow(
      color: Color(0xFF1E1B4B),
      offset: Offset(6, 6),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
  
  /// Pressed state: translate(3px, 3px) with zeroed shadow
  static const List<BoxShadow> elevationPressed = [];
  
  // MARK: - Ink Border
  
  static const BorderSide inkBorder = BorderSide(
    color: Color(0xFF1E1B4B),
    width: 2.5,
  );
  
  static const BorderSide inkBorderThin = BorderSide(
    color: Color(0xFF1E1B4B),
    width: 2.0,
  );
  
  // MARK: - Spacing (8px grid with 4px half-step)
  
  static const double spaceXs = 4.0;   // 0.25rem
  static const double spaceSm = 8.0;   // 0.5rem
  static const double spaceMd = 16.0;  // 1rem
  static const double spaceLg = 24.0;  // 1.5rem
  static const double spaceXl = 32.0;  // 2rem
  static const double gutter = 16.0;   // 1rem
  static const double margin = 20.0;   // 1.25rem
  
  // Safe capture dock offset
  static const double captureDockOffset = 88.0; // 5.5rem
  
  // MARK: - Category Colors
  
  static const Map<String, Color> categoryColors = {
    'ideas': Color(0xFF10E896),      // Electric Lime
    'tasks': Color(0xFFA855F7),      // Electric Violet
    'people': Color(0xFFFBBF24),     // Sunny Marigold
    'things': Color(0xFFFF5C8D),     // Bubblegum Pink
    'system': Color(0xFF38BDF8),     // Sky Pop
  };
  
  Color categoryColor(String category) => categoryColors[category] ?? inkBlack;
  
  // MARK: - ThemeExtension
  
  @override
  NeoComicTheme copyWith({
    Color? canvasCream,
    Color? canvasTint,
    Color? inkBlack,
    Color? electricLime,
    Color? electricViolet,
    Color? sunnyMarigold,
    Color? bubblegumPink,
    Color? skyPop,
  }) {
    return NeoComicTheme();
  }
  
  @override
  NeoComicTheme lerp(ThemeExtension<NeoComicTheme>? other, double t) {
    return this;
  }
}

/// Extension to easily access NeoComicTheme from BuildContext
extension NeoComicThemeExtension on BuildContext {
  NeoComicTheme get neoComic => Theme.of(this).extension<NeoComicTheme>()!;
  
  Color get canvasCream => neoComic.canvasCream;
  Color get canvasTint => neoComic.canvasTint;
  Color get inkBlack => neoComic.inkBlack;
  Color get electricLime => neoComic.electricLime;
  Color get electricViolet => neoComic.electricViolet;
  Color get sunnyMarigold => neoComic.sunnyMarigold;
  Color get bubblegumPink => neoComic.bubblegumPink;
  Color get skyPop => neoComic.skyPop;
  
  TextStyle get displayHero => neoComic.displayHero;
  TextStyle get displayHeroMobile => neoComic.displayHeroMobile;
  TextStyle get headlineXl => neoComic.headlineXl;
  TextStyle get headlineLg => neoComic.headlineLg;
  TextStyle get headlineMd => neoComic.headlineMd;
  TextStyle get headlineSm => neoComic.headlineSm;
  TextStyle get bodyLg => neoComic.bodyLg;
  TextStyle get bodyMd => neoComic.bodyMd;
  TextStyle get bodySm => neoComic.bodySm;
  TextStyle get labelLg => neoComic.labelLg;
  TextStyle get labelMd => neoComic.labelMd;
  TextStyle get labelSm => neoComic.labelSm;
  
  BorderRadius get radiusSm => neoComic.borderRadiusSm;
  BorderRadius get radiusDefault => neoComic.borderRadiusDefault;
  BorderRadius get radiusMd => neoComic.borderRadiusMd;
  BorderRadius get radiusLg => neoComic.borderRadiusLg;
  BorderRadius get radiusXl => neoComic.borderRadiusXl;
  BorderRadius get radiusFull => neoComic.borderRadiusFull;
  
  List<BoxShadow> get shadowElevation0 => NeoComicTheme.elevation0;
  List<BoxShadow> get shadowElevation1 => NeoComicTheme.elevation1;
  List<BoxShadow> get shadowElevation2 => NeoComicTheme.elevation2;
  List<BoxShadow> get shadowElevation3 => NeoComicTheme.elevation3;
  List<BoxShadow> get shadowElevationPressed => NeoComicTheme.elevationPressed;
  
  BorderSide get borderInk => NeoComicTheme.inkBorder;
  BorderSide get borderInkThin => NeoComicTheme.inkBorderThin;
  
  double get spaceXs => NeoComicTheme.spaceXs;
  double get spaceSm => NeoComicTheme.spaceSm;
  double get spaceMd => NeoComicTheme.spaceMd;
  double get spaceLg => NeoComicTheme.spaceLg;
  double get spaceXl => NeoComicTheme.spaceXl;
  double get gutter => NeoComicTheme.gutter;
  double get margin => NeoComicTheme.margin;
  double get captureDockOffset => NeoComicTheme.captureDockOffset;
  
  Color categoryColor(String category) => neoComic.categoryColor(category);
}

/// Helper function to create the complete ThemeData with Neo-Comic theme
ThemeData createNeoComicTheme({required Brightness brightness}) {
  final baseTheme = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: const Color(0xFF10E896),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFF10E896),
      onPrimaryContainer: const Color(0xFF00633D),
      secondary: const Color(0xFFA855F7),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFF9C48EA),
      onSecondaryContainer: const Color(0xFFFFFBFF),
      tertiary: const Color(0xFFFF5C8D),
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: const Color(0xFFFFB9C7),
      onTertiaryContainer: const Color(0xFFA7134D),
      error: const Color(0xFFBA1A1A),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF93000A),
      surface: const Color(0xFFFCF8FF),
      onSurface: const Color(0xFF181445),
      surfaceContainerHighest: const Color(0xFFE3DFFF),
      onSurfaceVariant: const Color(0xFF3B4A40),
      outline: const Color(0xFF6B7B6F),
      outlineVariant: const Color(0xFFBACBBD),
      shadow: const Color(0xFF1E1B4B),
      inverseSurface: const Color(0xFF2D2A5B),
      onInverseSurface: const Color(0xFFF3EEFF),
      inversePrimary: const Color(0xFF00E292),
      surfaceTint: const Color(0xFF006D43),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFDF5),
    fontFamily: 'PlusJakartaSans',
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 44,
        fontWeight: FontWeight.w800,
        height: 52/44,
        letterSpacing: -0.03,
        color: Color(0xFF1E1B4B),
      ),
      displayMedium: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 42/34,
        letterSpacing: -0.02,
        color: Color(0xFF1E1B4B),
      ),
      displaySmall: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 38/32,
        letterSpacing: -0.02,
        color: Color(0xFF1E1B4B),
      ),
      headlineLarge: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30/24,
        letterSpacing: -0.01,
        color: Color(0xFF1E1B4B),
      ),
      headlineMedium: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26/20,
        color: Color(0xFF1E1B4B),
      ),
      headlineSmall: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 22/16,
        letterSpacing: 0.01,
        color: Color(0xFF1E1B4B),
      ),
      titleLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 24/16,
        color: Color(0xFF181445),
      ),
      titleMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20/14,
        color: Color(0xFF181445),
      ),
      titleSmall: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16/12,
        color: Color(0xFF3B4A40),
      ),
      bodyLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 24/16,
        color: Color(0xFF181445),
      ),
      bodyMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20/14,
        color: Color(0xFF181445),
      ),
      bodySmall: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16/12,
        color: Color(0xFF3B4A40),
      ),
      labelLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w800,
        height: 18/14,
        letterSpacing: 0.02,
        color: Color(0xFF1E1B4B),
      ),
      labelMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 12,
        fontWeight: FontWeight.w800,
        height: 16/12,
        letterSpacing: 0.03,
        color: Color(0xFF1E1B4B),
      ),
      labelSmall: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 10,
        fontWeight: FontWeight.w800,
        height: 14/10,
        letterSpacing: 0.05,
        color: Color(0xFF1E1B4B),
      ),
    ),
    extensions: [NeoComicTheme()],
  );
  
  return baseTheme;
}