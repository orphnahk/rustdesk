import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/classic_theme.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double contrast(Color a, Color b) {
    final x = Color.alphaBlend(a, b).computeLuminance() + 0.05;
    final y = b.computeLuminance() + 0.05;
    return x > y ? x / y : y / x;
  }

  test('text stays readable on light and dark accents', () {
    for (final accent in const [
      Color(0xFFA6A5A1),
      Color(0xFF413F3D),
      Color(0xFF99EBFF),
      Color(0xFF003E92),
    ]) {
      final scheme =
          ClassicTheme.build(MyTheme.darkTheme, accent: accent).colorScheme;
      expect(scheme.primary, accent);
      expect(contrast(scheme.onPrimary, accent), greaterThan(4.5));
    }
  });

  test('both themes keep the extensions the app looks up', () {
    for (final base in [MyTheme.lightTheme, MyTheme.darkTheme]) {
      final theme = ClassicTheme.build(base);
      expect(theme.brightness, base.brightness);
      expect(theme.extension<ColorThemeExtension>(), isNotNull);
      expect(theme.extension<TabbarTheme>(), isNotNull);
    }
  });
}
