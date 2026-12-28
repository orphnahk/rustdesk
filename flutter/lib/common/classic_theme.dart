import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/utils/platform_channel.dart';

/// Neutral colors of the classic layout. The dark set is the RustyFiles one,
/// with its translucent window colors flattened over Mica's fallback color.
class ClassicPalette {
  final Color window;
  final Color bar;
  final Color content;
  final Color card;
  final Color preview;
  final Color text;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color hover;
  final Color selection;
  final Color danger;
  final Color online;
  final Color fallbackAccent;

  const ClassicPalette({
    required this.window,
    required this.bar,
    required this.content,
    required this.card,
    required this.preview,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.hover,
    required this.selection,
    required this.danger,
    required this.online,
    required this.fallbackAccent,
  });

  static const dark = ClassicPalette(
    window: Color(0xFF202020),
    bar: Color(0xFF2C2C2C),
    content: Color(0xFF1B1B1B),
    card: Color(0xFF2C2C2C),
    preview: Color(0xFF383838),
    text: Color(0xF0FFFFFF),
    textSecondary: Color(0xB3FFFFFF),
    textTertiary: Color(0x75FFFFFF),
    border: Color(0x14FFFFFF),
    hover: Color(0x0FFFFFFF),
    selection: Color(0x16FFFFFF),
    danger: Color(0xFFFF99A4),
    online: Color(0xFF6CCB5F),
    fallbackAccent: Color(0xFFA6A5A1),
  );

  static const light = ClassicPalette(
    window: Color(0xFFF3F3F3),
    bar: Color(0xFFEBEBEB),
    content: Color(0xFFF9F9F9),
    card: Color(0xFFFFFFFF),
    preview: Color(0xFFA3A3A3),
    text: Color(0xE4000000),
    textSecondary: Color(0x9E000000),
    textTertiary: Color(0x72000000),
    border: Color(0x17000000),
    hover: Color(0x0A000000),
    selection: Color(0x12000000),
    danger: Color(0xFFC42B1C),
    online: Color(0xFF0F7B0F),
    fallbackAccent: Color(0xFF413F3D),
  );

  static ClassicPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static ClassicPalette of(BuildContext context) =>
      forBrightness(Theme.of(context).brightness);
}

class ClassicTheme {
  static const double radius = 4;
  static const double cardRadius = 8;

  /// Same colours as the ring in `res/icon.ico`.
  static const logoGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFB985), Color(0xFFFF7225)]);

  static bool _enabled = false;
  static final Map<Brightness, Color> _accents = {};

  /// Whether the classic layout is in use, as of the last [apply].
  static bool get enabled => _enabled;

  /// The accent for widgets that do not take their color from the theme.
  static Color get accent {
    if (!_enabled) return MyTheme.accent;
    final brightness = MyTheme.currentThemeMode() == ThemeMode.dark
        ? Brightness.dark
        : Brightness.light;
    return _accents[brightness] ?? MyTheme.accent;
  }

  /// Fills that carry white text or icons, for which [accent] may be too light.
  static const Color _solid = Color(0xFF5F5F5F);
  static Color get solid => _enabled ? _solid : MyTheme.accent;
  static Color get solid80 =>
      _enabled ? _solid.withOpacity(0.6) : MyTheme.accent80;
  static Color get selectedRow => _enabled ? _solid : MyTheme.button;

  static Color get button => _enabled ? accent : MyTheme.button;
  static Color get buttonText => _enabled ? onAccent(accent) : Colors.white;

  static bool _mica = false;
  static bool _windowReady = false;

  /// The main window's own fill, and the one of the page in it. They let the
  /// Mica Alt material through where [enableMica] has turned it on.
  static Color windowFill(BuildContext context) => _enabled && _mica
      ? ClassicPalette.of(context).window.withOpacity(0.4)
      : Theme.of(context).colorScheme.background;
  static Color pageFill(BuildContext context) => _enabled && _mica
      ? ClassicPalette.of(context).content.withOpacity(0.45)
      : Theme.of(context).scaffoldBackgroundColor;

  /// Call once the main window is shown at full opacity.
  static Future<void> enableMica() {
    _windowReady = true;
    return syncMica();
  }

  /// Follows a change of the theme or of the layout option.
  static Future<void> syncMica() async {
    if (!_windowReady || !_readEnabled()) return;
    final mica = await RdPlatformChannel.instance
        .setMicaAlt(dark: MyTheme.currentThemeMode() == ThemeMode.dark);
    if (mica == _mica) return;
    _mica = mica;
    reloadCurrentWindow();
  }

  static bool _readEnabled() =>
      isDesktop &&
      !bind.isIncomingOnly() &&
      mainGetLocalBoolOptionSync(kOptionEnableClassicLayout);

  static ThemeData apply(ThemeData base) {
    _enabled = _readEnabled();
    if (!_enabled) return base;
    final theme = build(base,
        accent: isWindows ? windowsAccentColor(base.brightness) : null);
    _accents[base.brightness] = theme.colorScheme.primary;
    return theme;
  }

  static Color onAccent(Color accent) =>
      ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
          ? Colors.white
          : const Color(0xE6000000);

  static ThemeData build(ThemeData base, {Color? accent}) {
    final isDark = base.brightness == Brightness.dark;
    final p = ClassicPalette.forBrightness(base.brightness);
    final primary = accent ?? p.fallbackAccent;
    final onPrimary = onAccent(primary);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final outline = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cardRadius),
      side: BorderSide(color: p.border),
    );
    const buttonText = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color),
        );
    MaterialStateProperty<Color?> whenSelected(Color selected) =>
        MaterialStateProperty.resolveWith((states) =>
            states.contains(MaterialState.selected) &&
                    !states.contains(MaterialState.disabled)
                ? selected
                : null);
    final tabbar = isDark ? TabbarTheme.dark : TabbarTheme.light;
    final colors =
        isDark ? ColorThemeExtension.dark : ColorThemeExtension.light;

    return base.copyWith(
      scaffoldBackgroundColor: p.content,
      dialogBackgroundColor: p.card,
      hoverColor: p.hover,
      cardColor: p.card,
      hintColor: p.textTertiary,
      dividerColor: p.border,
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        onPrimary: onPrimary,
        secondary: primary,
        onSecondary: onPrimary,
        background: p.window,
        surface: p.card,
        error: p.danger,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: isWindows ? 'Segoe UI Variable Text' : null,
        fontFamilyFallback: isWindows ? const ['Segoe UI'] : null,
        bodyColor: p.text,
        displayColor: p.text,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.text,
        selectionColor: primary.withOpacity(0.4),
      ),
      dialogTheme: DialogTheme(elevation: 15, shape: outline),
      popupMenuTheme: PopupMenuThemeData(color: p.card, shape: outline),
      menuBarTheme: MenuBarThemeData(
          style: MenuStyle(backgroundColor: MaterialStatePropertyAll(p.bar))),
      menuTheme: MenuThemeData(
          style: MenuStyle(backgroundColor: MaterialStatePropertyAll(p.card))),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: p.window,
        filled: true,
        isDense: true,
        border: inputBorder(p.border),
        enabledBorder: inputBorder(p.border),
        focusedBorder: inputBorder(primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledForegroundColor: p.textTertiary,
          disabledBackgroundColor: p.selection,
          textStyle: buttonText,
          elevation: 0,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.hover,
          foregroundColor: p.text,
          disabledForegroundColor: p.textTertiary,
          textStyle: buttonText,
          side: BorderSide(color: p.border),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          textStyle: buttonText,
          foregroundColor: p.text,
          disabledForegroundColor: p.textTertiary,
          shape: shape,
        ),
      ),
      checkboxTheme: base.checkboxTheme.copyWith(
        fillColor: whenSelected(primary),
        checkColor: MaterialStatePropertyAll(onPrimary),
      ),
      radioTheme: base.radioTheme.copyWith(fillColor: whenSelected(primary)),
      extensions: <ThemeExtension<dynamic>>[
        colors.copyWith(
          border: p.border,
          border3: p.border,
          highlight: p.selection,
          divider: p.border,
        ),
        tabbar.copyWith(
          selectedTabIconColor: primary,
          unSelectedTabIconColor: p.textTertiary,
          selectedTextColor: p.text,
          unSelectedTextColor: p.textSecondary,
          dividerColor: p.border,
          hoverColor: p.hover,
          selectedTabBackgroundColor: p.selection,
        ),
      ],
    );
  }
}
