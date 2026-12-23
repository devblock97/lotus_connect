import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_theme.dart';
import 'package:lotus_connect/app/theme/theme_extensions.dart';

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linearize(color.r);
  final g = linearize(color.g);
  final b = linearize(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

ThemeData _buildThemeWithoutFontErrors(AppThemeMode mode) {
  late ThemeData theme;
  runZonedGuarded(
    () {
      theme = AppTheme.getTheme(mode);
    },
    (error, _) {
      // GoogleFonts triggers an async font fetch that isn't bundled in tests.
    },
  );
  return theme;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppTheme MindfulMe botanical palette', () {
    for (final mode in AppThemeMode.values) {
      test('builds $mode theme with expected core tokens and extensions', () {
        final theme = _buildThemeWithoutFontErrors(mode);
        final scheme = theme.colorScheme;

        expect(scheme.primary, AppColor.primary.byMode(mode));
        expect(scheme.onPrimary, AppColor.onPrimary.byMode(mode));
        expect(
          theme.scaffoldBackgroundColor,
          AppColor.background.byMode(mode),
        );
        expect(theme.cardColor, AppColor.cardSurface.byMode(mode));
        expect(
          theme.scaffoldBackgroundColor,
          isNot(equals(theme.cardColor)),
          reason: 'Cards should separate cleanly from the scaffold canvas.',
        );

        final modeExt = theme.extension<AppThemeModeExtension>();
        expect(modeExt?.mode, mode);

        final chatExt = theme.extension<AppChatTheme>();
        expect(chatExt, isNotNull);
        expect(chatExt?.userBubbleBg, AppColor.userBubbleBg.byMode(mode));
        expect(chatExt?.aiBubbleBg, AppColor.aiBubbleBg.byMode(mode));
      });

      test('$mode primary and surface pairs meet WCAG AA contrast (>= 4.5)',
          () {
        final scheme = AppTheme.colorSchemeFor(mode);
        expect(
          _contrastRatio(scheme.primary, scheme.onPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(scheme.surface, scheme.onSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            AppColor.background.byMode(mode),
            AppColor.textPrimary.byMode(mode),
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            AppColor.background.byMode(mode),
            AppColor.textSecondary.byMode(mode),
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
          ),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    test('uses pill shapes for primary button and chip themes', () {
      final light = _buildThemeWithoutFontErrors(AppThemeMode.light);
      expect(
        light.filledButtonTheme.style?.shape?.resolve({}),
        isA<StadiumBorder>(),
      );
      expect(
        light.elevatedButtonTheme.style?.shape?.resolve({}),
        isA<StadiumBorder>(),
      );
      expect(
        light.outlinedButtonTheme.style?.shape?.resolve({}),
        isA<StadiumBorder>(),
      );
      expect(light.chipTheme.shape, isA<StadiumBorder>());
    });
  });
}
