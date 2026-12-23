import 'package:flutter/material.dart';
import 'package:lotus_connect/app/theme/app_theme_mode.dart';
import 'package:lotus_connect/app/theme/theme_extensions.dart';

@immutable
class AppModeColor {
  const AppModeColor({
    required this.light,
    required this.dark,
    required this.sepia,
  });
  const AppModeColor.all(Color color)
      : light = color,
        dark = color,
        sepia = color;

  final Color light;
  final Color dark;
  final Color sepia;

  Color byMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => light,
        AppThemeMode.dark => dark,
        AppThemeMode.sepia => sepia,
      };

  Color of(BuildContext context) => byMode(AppColor.modeOf(context));
}

class AppColor {
  const AppColor._();

  static AppThemeMode modeOf(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeModeExtension>();
    if (ext != null) return ext.mode;
    return theme.brightness == Brightness.dark
        ? AppThemeMode.dark
        : AppThemeMode.light;
  }

  // ---------------------------------------------------------------------------
  // Material 3 Core ColorScheme Tokens (MindfulMe Calm Botanical Palette)
  // ---------------------------------------------------------------------------

  static const AppModeColor primary = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF7BC4B8),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor onPrimary = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF0E3331),
    sepia: Color(0xFFFFFFFF),
  );

  static const AppModeColor primaryContainer = AppModeColor(
    light: Color(0xFFE1F2EE),
    dark: Color(0xFF1F4A48),
    sepia: Color(0xFFDFECE6),
  );

  static const AppModeColor onPrimaryContainer = AppModeColor(
    light: Color(0xFF163B3A),
    dark: Color(0xFFD7F1EB),
    sepia: Color(0xFF1B3833),
  );

  static const AppModeColor secondary = AppModeColor(
    light: Color(0xFF7E6BB3),
    dark: Color(0xFFC4B5ED),
    sepia: Color(0xFF826D85),
  );

  static const AppModeColor onSecondary = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF2D204D),
    sepia: Color(0xFFFFFFFF),
  );

  static const AppModeColor secondaryContainer = AppModeColor(
    light: Color(0xFFEFEAFF),
    dark: Color(0xFF3A3059),
    sepia: Color(0xFFEBE1EC),
  );

  static const AppModeColor onSecondaryContainer = AppModeColor(
    light: Color(0xFF322457),
    dark: Color(0xFFEFEAFF),
    sepia: Color(0xFF342536),
  );

  static const AppModeColor tertiary = AppModeColor(
    light: Color(0xFFD9826C),
    dark: Color(0xFFF0AD96),
    sepia: Color(0xFFB56850),
  );

  static const AppModeColor onTertiary = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF4E1F13),
    sepia: Color(0xFFFFFFFF),
  );

  static const AppModeColor tertiaryContainer = AppModeColor(
    light: Color(0xFFFCEBE4),
    dark: Color(0xFF573026),
    sepia: Color(0xFFF3E0D6),
  );

  static const AppModeColor onTertiaryContainer = AppModeColor(
    light: Color(0xFF542519),
    dark: Color(0xFFFCEBE4),
    sepia: Color(0xFF482217),
  );

  static const AppModeColor error = AppModeColor(
    light: Color(0xFFD32F2F),
    dark: Color(0xFFFFB4AB),
    sepia: Color(0xFFB43E2B),
  );

  static const AppModeColor onError = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF690005),
    sepia: Color(0xFFFFFFFF),
  );

  static const AppModeColor surface = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF1C2628),
    sepia: Color(0xFFFCF8F0),
  );

  static const AppModeColor onSurface = AppModeColor(
    light: Color(0xFF1E2D2E),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor surfaceContainerHighest = AppModeColor(
    light: Color(0xFFF1EFEA),
    dark: Color(0xFF283538),
    sepia: Color(0xFFEDE4D3),
  );

  static const AppModeColor onSurfaceVariant = AppModeColor(
    light: Color(0xFF637374),
    dark: Color(0xFFA1B2B1),
    sepia: Color(0xFF6D6153),
  );

  static const AppModeColor outline = AppModeColor(
    light: Color(0xFF9AA7A7),
    dark: Color(0xFF6E8080),
    sepia: Color(0xFF998C7A),
  );

  static const AppModeColor outlineVariant = AppModeColor(
    light: Color(0xFFE8E4DC),
    dark: Color(0xFF2A3739),
    sepia: Color(0xFFE1D6C3),
  );

  // ---------------------------------------------------------------------------
  // Pastel Category / Accent Tokens (Chips, Tags, Quick Cards & Moods)
  // ---------------------------------------------------------------------------

  static const AppModeColor pastelSageTint = AppModeColor(
    light: Color(0xFFE9F5E1),
    dark: Color(0xFF243B29),
    sepia: Color(0xFFE5EEDB),
  );

  static const AppModeColor pastelSageAccent = AppModeColor(
    light: Color(0xFF4E8A58),
    dark: Color(0xFF9AD49E),
    sepia: Color(0xFF4F7A4D),
  );

  static const AppModeColor pastelLavenderTint = AppModeColor(
    light: Color(0xFFEFEAFF),
    dark: Color(0xFF342C4F),
    sepia: Color(0xFFECE2EE),
  );

  static const AppModeColor pastelLavenderAccent = AppModeColor(
    light: Color(0xFF7E6BB3),
    dark: Color(0xFFC4B5ED),
    sepia: Color(0xFF7D6782),
  );

  static const AppModeColor pastelPeachTint = AppModeColor(
    light: Color(0xFFFCEBE4),
    dark: Color(0xFF4D2E25),
    sepia: Color(0xFFF4E2D8),
  );

  static const AppModeColor pastelPeachAccent = AppModeColor(
    light: Color(0xFFD9826C),
    dark: Color(0xFFF0AD96),
    sepia: Color(0xFFB86952),
  );

  static const AppModeColor pastelSunTint = AppModeColor(
    light: Color(0xFFFDF3D7),
    dark: Color(0xFF473B1E),
    sepia: Color(0xFFF5EBD0),
  );

  static const AppModeColor pastelSunAccent = AppModeColor(
    light: Color(0xFFC99324),
    dark: Color(0xFFF2CE6B),
    sepia: Color(0xFFB58425),
  );

  static const AppModeColor pastelSkyTint = AppModeColor(
    light: Color(0xFFE6F1FC),
    dark: Color(0xFF1F3447),
    sepia: Color(0xFFE3ECF2),
  );

  static const AppModeColor pastelSkyAccent = AppModeColor(
    light: Color(0xFF528BC8),
    dark: Color(0xFF9BC5F0),
    sepia: Color(0xFF517A9C),
  );

  static const AppModeColor pastelBlushTint = AppModeColor(
    light: Color(0xFFFCE8EB),
    dark: Color(0xFF4A2830),
    sepia: Color(0xFFF3E1E3),
  );

  static const AppModeColor pastelBlushAccent = AppModeColor(
    light: Color(0xFFD66D7E),
    dark: Color(0xFFF2A7B3),
    sepia: Color(0xFFB8606E),
  );

  // ---------------------------------------------------------------------------
  // Brand & Chat Extension Tokens
  // ---------------------------------------------------------------------------

  static const AppModeColor brandAccent = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF7BC4B8),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor background = AppModeColor(
    light: Color(0xFFFAF8F4),
    dark: Color(0xFF121A1B),
    sepia: Color(0xFFF7F1E5),
  );

  static const AppModeColor cardSurface = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF1C2628),
    sepia: Color(0xFFFCF8F0),
  );

  static const AppModeColor textPrimary = AppModeColor(
    light: Color(0xFF1E2D2E),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor textSecondary = AppModeColor(
    light: Color(0xFF637374),
    dark: Color(0xFFA1B2B1),
    sepia: Color(0xFF6D6153),
  );

  static const AppModeColor userBubbleBg = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF225452),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor userBubbleFg = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFFFFFFFF),
  );

  static const AppModeColor aiBubbleBg = AppModeColor(
    light: Color(0xFFF2F0EB),
    dark: Color(0xFF1E2A2C),
    sepia: Color(0xFFEFE7D8),
  );

  static const AppModeColor aiBubbleFg = AppModeColor(
    light: Color(0xFF1E2D2E),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor codeBlockBg = AppModeColor(
    light: Color(0xFF262938),
    dark: Color(0xFF202430),
    sepia: Color(0xFF46332E),
  );

  static const AppModeColor codeBlockHeaderBg = AppModeColor(
    light: Color(0xFF1F2230),
    dark: Color(0xFF1A1D27),
    sepia: Color(0xFF362622),
  );

  static const AppModeColor codeBlockCanvas = AppModeColor(
    light: Color(0xFF181A24),
    dark: Color(0xFF161922),
    sepia: Color(0xFF2D1F1B),
  );

  // ---------------------------------------------------------------------------
  // Base Neutrals, Ink & Dividers
  // ---------------------------------------------------------------------------

  static const AppModeColor transparent = AppModeColor.all(Colors.transparent);
  static const AppModeColor white = AppModeColor.all(Colors.white);
  static const AppModeColor black = AppModeColor.all(Colors.black);

  static const AppModeColor inkPrimary = AppModeColor(
    light: Color(0xFF1E2D2E),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor inkSolid = AppModeColor(
    light: Color(0xFF162425),
    dark: Color(0xFFFFFFFF),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor inkSecondary = AppModeColor(
    light: Color(0x991E2D2E),
    dark: Colors.white60,
    sepia: Color(0xFF5C4E39),
  );

  static const AppModeColor inkTertiary = AppModeColor(
    light: Color(0x731E2D2E),
    dark: Colors.white54,
    sepia: Color(0xFF796556),
  );

  static const AppModeColor inkMuted = AppModeColor(
    light: Color(0xFF7E8E8E),
    dark: Color(0xFF94A6A5),
    sepia: Color(0xFF796556),
  );

  static const AppModeColor inkMutedStrong = AppModeColor(
    light: Color(0xFF3A4B4C),
    dark: Color(0xFFCDE0DD),
    sepia: Color(0xFF4A3B32),
  );

  static const AppModeColor inkMutedDark = AppModeColor(
    light: Color(0xFF566768),
    dark: Color(0xFF9CB0AE),
    sepia: Color(0xFF5C4E39),
  );

  static const AppModeColor inkMutedMedium = AppModeColor(
    light: Color(0xFF6B7C7C),
    dark: Color(0xFF8FA1A0),
    sepia: Color(0xFF796556),
  );

  static const AppModeColor inkSubtle = AppModeColor(
    light: Color(0xFFB5BDBB),
    dark: Color(0xFF627474),
    sepia: Color(0xFF9C8972),
  );

  static const AppModeColor dividerSubtle = AppModeColor(
    light: Color(0x1F1E2D2E),
    dark: Color(0x1FEFF4F3),
    sepia: Color(0x264A3B32),
  );

  static const AppModeColor borderFaint = AppModeColor(
    light: Color(0x121E2D2E),
    dark: Color(0x14EFF4F3),
    sepia: Color(0x1F4A3B32),
  );

  static const AppModeColor shadow = AppModeColor(
    light: Color(0x121E2D2E),
    dark: Color(0x4D081011),
    sepia: Color(0x1F3B2F1E),
  );

  static const AppModeColor scrim = AppModeColor(
    light: Color(0x8A1E2D2E),
    dark: Colors.black54,
    sepia: Color(0x8A2C1D18),
  );

  // ---------------------------------------------------------------------------
  // Surfaces, Cards, Inputs, Skeletons & Auth
  // ---------------------------------------------------------------------------

  static const AppModeColor surfaceElevated = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF233032),
    sepia: Color(0xFFFCF8F0),
  );

  static const AppModeColor surfaceSheet = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF182224),
    sepia: Color(0xFFFAF6EE),
  );

  static const AppModeColor surfaceCard = AppModeColor(
    light: Color(0xFFFFFFFF),
    dark: Color(0xFF1C2628),
    sepia: Color(0xFFFCF8F0),
  );

  static const AppModeColor surfaceMuted = AppModeColor(
    light: Color(0xFFF4F2ED),
    dark: Color(0xFF232F32),
    sepia: Color(0xFFF0E6D4),
  );

  static const AppModeColor surfaceTrack = AppModeColor(
    light: Color(0xFFF3F1EC),
    dark: Color(0xFF1F2B2D),
    sepia: Color(0xFFEFE7D6),
  );

  static const AppModeColor surfacePill = AppModeColor(
    light: Color(0xFFF2F0EB),
    dark: Color(0xFF273437),
    sepia: Color(0xFFEBE0CC),
  );

  static const AppModeColor feedBackground = AppModeColor(
    light: Color(0xFFFAF8F4),
    dark: Color(0xFF121A1B),
    sepia: Color(0xFFF7F1E5),
  );

  static const AppModeColor secondaryControlBg = AppModeColor(
    light: Color(0xFFEDEAE3),
    dark: Color(0xFF2B393C),
    sepia: Color(0xFFEBE0CC),
  );

  static const AppModeColor storyCardEmptyBg = AppModeColor(
    light: Color(0xFFEEECE6),
    dark: Color(0xFF232F32),
    sepia: Color(0xFFEDE3D0),
  );

  static const AppModeColor skeletonBase = AppModeColor(
    light: Color(0xFFEDEAE3),
    dark: Color(0xFF1C2628),
    sepia: Color(0xFFEDE3D0),
  );

  static const AppModeColor skeletonHighlight = AppModeColor(
    light: Color(0xFFF6F4EF),
    dark: Color(0xFF273437),
    sepia: Color(0xFFF6EFE2),
  );

  static const AppModeColor mediaPlaceholder = AppModeColor(
    light: Color(0xFFF2F0EB),
    dark: Color(0xFF1E292B),
    sepia: Color(0xFFEEE5D3),
  );

  static const AppModeColor mediaTileBg = AppModeColor(
    light: Color(0xFFEEECE6),
    dark: Color(0xFF243134),
    sepia: Color(0xFFEEE5D3),
  );

  static const AppModeColor mediaGradientStart = AppModeColor(
    light: Color(0xFFE8EFEA),
    dark: Color(0xFF243334),
    sepia: Color(0xFFEFE7D6),
  );

  static const AppModeColor mediaGradientEnd = AppModeColor(
    light: Color(0xFFD8E5E2),
    dark: Color(0xFF182224),
    sepia: Color(0xFFE2D5C1),
  );

  static const AppModeColor postAttachmentGradientStart = AppModeColor(
    light: Color(0xFFF5F3EE),
    dark: Color(0xFF263336),
    sepia: Color(0xFFF5EFE2),
  );

  static const AppModeColor postAttachmentGradientEnd = AppModeColor(
    light: Color(0xFFEAE7DF),
    dark: Color(0xFF1B2527),
    sepia: Color(0xFFEAE0CE),
  );

  static const AppModeColor authBackground = AppModeColor(
    light: Color(0xFFFAF8F4),
    dark: Color(0xFF121A1B),
    sepia: Color(0xFFF7F1E5),
  );

  static const AppModeColor authInk = AppModeColor(
    light: Color(0xFF1E2D2E),
    dark: Color(0xFFEFF4F3),
    sepia: Color(0xFF372F27),
  );

  static const AppModeColor authDivider = AppModeColor(
    light: Color(0xFFEEEBE4),
    dark: Color(0xFF263335),
    sepia: Color(0xFFE5D9C5),
  );

  static const AppModeColor authBorder = AppModeColor(
    light: Color(0xFFE8E4DC),
    dark: Color(0xFF304043),
    sepia: Color(0xFFE2D5C1),
  );

  static const AppModeColor authCtaBg = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF7BC4B8),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor authCtaFg = AppModeColor(
    light: Colors.white,
    dark: Color(0xFF0E3331),
    sepia: Colors.white,
  );

  // ---------------------------------------------------------------------------
  // Semantic Status & Social Action Colors
  // ---------------------------------------------------------------------------

  static const AppModeColor socialBlue = AppModeColor(
    light: Color(0xFF1877F2),
    dark: Color(0xFF3B82F6),
    sepia: Color(0xFF2563EB),
  );

  static const AppModeColor socialBlueTint = AppModeColor(
    light: Color(0xFFE7F3FF),
    dark: Color(0x2E1877F2),
    sepia: Color(0x242563EB),
  );

  static const AppModeColor actionBlue = AppModeColor(
    light: Color(0xFF0095F6),
    dark: Color(0xFF38BDF8),
    sepia: Color(0xFF0284C7),
  );

  static const AppModeColor infoBlue = AppModeColor(
    light: Color(0xFF2196F3),
    dark: Color(0xFF60A5FA),
    sepia: Color(0xFF1D4ED8),
  );

  static const AppModeColor blueAccent = AppModeColor(
    light: Colors.blueAccent,
    dark: Color(0xFF60A5FA),
    sepia: Color(0xFF2563EB),
  );

  static const AppModeColor blueStrong = AppModeColor(
    light: Color(0xFF1E88E5),
    dark: Color(0xFF60A5FA),
    sepia: Color(0xFF1D4ED8),
  );

  static const AppModeColor danger = AppModeColor(
    light: Colors.red,
    dark: Color(0xFFF87171),
    sepia: Color(0xFFB91C1C),
  );

  static const AppModeColor dangerAccent = AppModeColor(
    light: Colors.redAccent,
    dark: Color(0xFFFF6B6B),
    sepia: Color(0xFFC83E3B),
  );

  static const AppModeColor dangerSoft = AppModeColor(
    light: Color(0xFFFFEBEE),
    dark: Color(0x29F87171),
    sepia: Color(0x26B91C1C),
  );

  static const AppModeColor likeRed = AppModeColor(
    light: Color(0xFFED4956),
    dark: Color(0xFFFF5A67),
    sepia: Color(0xFFC93B47),
  );

  static const AppModeColor badgeRed = AppModeColor(
    light: Color(0xFFE41E3F),
    dark: Color(0xFFFF4B66),
    sepia: Color(0xFFC82333),
  );

  static const AppModeColor success = AppModeColor(
    light: Color(0xFF16A34A),
    dark: Color(0xFF34C759),
    sepia: Color(0xFF2E7D32),
  );

  static const AppModeColor successGreen = AppModeColor(
    light: Colors.green,
    dark: Color(0xFF4ADE80),
    sepia: Color(0xFF2E7D32),
  );

  static const AppModeColor successBright = AppModeColor(
    light: Color(0xFF10B981),
    dark: Color(0xFF34D399),
    sepia: Color(0xFF2F855A),
  );

  static const AppModeColor onlineGreen = AppModeColor(
    light: Color(0xFF22C55E),
    dark: Color(0xFF4ADE80),
    sepia: Color(0xFF38A169),
  );

  static const AppModeColor terminalGreen = AppModeColor(
    light: Colors.greenAccent,
    dark: Colors.greenAccent,
    sepia: Color(0xFF69F0AE),
  );

  static const AppModeColor postPhotoGreen = AppModeColor(
    light: Color(0xFF4CAF50),
    dark: Color(0xFF66BB6A),
    sepia: Color(0xFF388E3C),
  );

  static const AppModeColor postDocumentGreenStart = AppModeColor(
    light: Color(0xFF2E7D32),
    dark: Color(0xFF2E7D32),
    sepia: Color(0xFF33691E),
  );

  static const AppModeColor postDocumentGreenEnd = AppModeColor(
    light: Color(0xFF1B5E20),
    dark: Color(0xFF1B5E20),
    sepia: Color(0xFF1B5E20),
  );

  static const AppModeColor warning = AppModeColor(
    light: Color(0xFFFFB300),
    dark: Color(0xFFFBBF24),
    sepia: Color(0xFFD97706),
  );

  static const AppModeColor amber = AppModeColor(
    light: Colors.amber,
    dark: Color(0xFFFBBF24),
    sepia: Color(0xFFD97706),
  );

  static const AppModeColor amberStrong = AppModeColor(
    light: Color(0xFFFF8F00),
    dark: Color(0xFFF59E0B),
    sepia: Color(0xFFB45309),
  );

  static const AppModeColor warningSoft = AppModeColor(
    light: Color(0xFFFFF8E1),
    dark: Color(0x29FBBF24),
    sepia: Color(0x26D97706),
  );

  static const AppModeColor warningBorder = AppModeColor(
    light: Color(0xFFFFE082),
    dark: Color(0x59FBBF24),
    sepia: Color(0x4DD97706),
  );

  static const AppModeColor warningYellow = AppModeColor(
    light: Color(0xFFFBC02D),
    dark: Color(0xFFFACC15),
    sepia: Color(0xFFCA8A04),
  );

  static const AppModeColor orange = AppModeColor(
    light: Colors.orange,
    dark: Color(0xFFFB923C),
    sepia: Color(0xFFC2410C),
  );

  static const AppModeColor deepOrange = AppModeColor(
    light: Colors.deepOrange,
    dark: Color(0xFFFF7043),
    sepia: Color(0xFFBF360C),
  );

  static const AppModeColor reactionPink = AppModeColor(
    light: Color(0xFFE91E63),
    dark: Color(0xFFF472B6),
    sepia: Color(0xFFBE185D),
  );

  static const AppModeColor purpleAccent = AppModeColor(
    light: Color(0xFF9C27B0),
    dark: Color(0xFFA855F7),
    sepia: Color(0xFF7E22CE),
  );

  static const AppModeColor purpleSoft = AppModeColor(
    light: Color(0xFFA855F7),
    dark: Color(0xFFC084FC),
    sepia: Color(0xFF7E22CE),
  );

  static const AppModeColor blueGrey = AppModeColor(
    light: Colors.blueGrey,
    dark: Color(0xFF94A3B8),
    sepia: Color(0xFF78716C),
  );

  // ---------------------------------------------------------------------------
  // Calls & Ringing Colors
  // ---------------------------------------------------------------------------

  static const AppModeColor callRingingBgStart = AppModeColor(
    light: Color(0xFFE8E5E0),
    dark: Color(0xFF1E293B),
    sepia: Color(0xFFE6D8BC),
  );

  static const AppModeColor callRingingBgEnd = AppModeColor(
    light: Color(0xFFF7F5F2),
    dark: Color(0xFF0F172A),
    sepia: Color(0xFFF4ECD8),
  );

  static const AppModeColor callRipple = AppModeColor(
    light: Color(0xFF8B857B),
    dark: Color(0xFF94A3B8),
    sepia: Color(0xFF8A7A5F),
  );

  static const AppModeColor callConnectedBgStart = AppModeColor(
    light: Color(0xFF1E293B),
    dark: Color(0xFF1E293B),
    sepia: Color(0xFF2C1D18),
  );

  static const AppModeColor callConnectedBgEnd = AppModeColor(
    light: Color(0xFF0F172A),
    dark: Color(0xFF0F172A),
    sepia: Color(0xFF1A110D),
  );

  static const AppModeColor callControlBarBg = AppModeColor(
    light: Color(0xFF1E293B),
    dark: Color(0xFF1E293B),
    sepia: Color(0xFF2C1D18),
  );

  static const AppModeColor callAcceptGreen = AppModeColor(
    light: Color(0xFF34C759),
    dark: Color(0xFF34C759),
    sepia: Color(0xFF2E7D32),
  );

  static const AppModeColor callDeclineRed = AppModeColor(
    light: Color(0xFFD63A2F),
    dark: Color(0xFFD63A2F),
    sepia: Color(0xFFB91C1C),
  );

  // ---------------------------------------------------------------------------
  // Media, Video Player & Story Overlay Colors
  // ---------------------------------------------------------------------------

  static const AppModeColor mediaBackdrop = AppModeColor.all(Colors.black);
  static const AppModeColor mediaScrim87 = AppModeColor.all(Colors.black87);
  static const AppModeColor mediaScrim54 = AppModeColor.all(Colors.black54);
  static const AppModeColor mediaScrim45 = AppModeColor.all(Colors.black45);
  static const AppModeColor mediaScrim38 = AppModeColor.all(Colors.black38);
  static const AppModeColor mediaScrim26 = AppModeColor.all(Colors.black26);
  static const AppModeColor mediaScrim12 = AppModeColor.all(Colors.black12);

  static const AppModeColor onMedia = AppModeColor.all(Colors.white);
  static const AppModeColor onMedia70 = AppModeColor.all(Colors.white70);
  static const AppModeColor onMedia60 = AppModeColor.all(Colors.white60);
  static const AppModeColor onMedia54 = AppModeColor.all(Colors.white54);
  static const AppModeColor onMedia38 = AppModeColor.all(Colors.white38);
  static const AppModeColor onMedia30 = AppModeColor.all(Colors.white30);
  static const AppModeColor onMedia24 = AppModeColor.all(Colors.white24);
  static const AppModeColor onMedia12 = AppModeColor.all(Colors.white12);
  static const AppModeColor onMedia10 = AppModeColor.all(Colors.white10);

  static const AppModeColor mediaDarkSurface = AppModeColor(
    light: Color(0xFF1E1E24),
    dark: Color(0xFF1E1E24),
    sepia: Color(0xFF2A1E17),
  );

  static const AppModeColor mediaDarkSurfaceDeep = AppModeColor(
    light: Color(0xFF0F0F12),
    dark: Color(0xFF0F0F12),
    sepia: Color(0xFF1B130F),
  );

  static const AppModeColor mediaDarkCard = AppModeColor(
    light: Color(0xFF262626),
    dark: Color(0xFF262626),
    sepia: Color(0xFF33241C),
  );

  static const AppModeColor mediaDarkField = AppModeColor(
    light: Color(0xFF24242A),
    dark: Color(0xFF24242A),
    sepia: Color(0xFF2E2019),
  );

  static const AppModeColor mediaDarkIconBg = AppModeColor(
    light: Color(0xFF3E3E48),
    dark: Color(0xFF3E3E48),
    sepia: Color(0xFF4A372B),
  );

  static const AppModeColor mediaDarkTrack = AppModeColor(
    light: Color(0xFF4A4A58),
    dark: Color(0xFF4A4A58),
    sepia: Color(0xFF5A4538),
  );

  static const AppModeColor videoFallbackStart = AppModeColor(
    light: Color(0xFF263238),
    dark: Color(0xFF263238),
    sepia: Color(0xFF3E2723),
  );

  static const AppModeColor videoFallbackEnd = AppModeColor(
    light: Color(0xFF102027),
    dark: Color(0xFF102027),
    sepia: Color(0xFF1E130F),
  );

  static const AppModeColor mediaLoaderBg = AppModeColor(
    light: Color(0xFF212121),
    dark: Color(0xFF212121),
    sepia: Color(0xFF2C1D18),
  );

  static const AppModeColor storyDurationStart =
      AppModeColor.all(Color(0xFFFF2D55));
  static const AppModeColor storyDurationEnd =
      AppModeColor.all(Color(0xFFFF9500));
  static const AppModeColor storyDeleteRed =
      AppModeColor.all(Color(0xFFFF3B30));

  // ---------------------------------------------------------------------------
  // Livestream & Chill Tokens
  // ---------------------------------------------------------------------------

  static const AppModeColor livePink = AppModeColor(
    light: Color(0xFFFF0844),
    dark: Color(0xFFFF0844),
    sepia: Color(0xFFD91E48),
  );

  static const AppModeColor livePinkGlow = AppModeColor(
    light: Color(0x66FF0844),
    dark: Color(0x66FF0844),
    sepia: Color(0x66D91E48),
  );

  static const AppModeColor liveCoral = AppModeColor(
    light: Color(0xFFFF4E50),
    dark: Color(0xFFFF4E50),
    sepia: Color(0xFFE05252),
  );

  static const AppModeColor livePeach = AppModeColor.all(Color(0xFFFFB199));
  static const AppModeColor liveCrimson = AppModeColor.all(Color(0xFFFF2D55));
  static const AppModeColor liveOrange = AppModeColor.all(Color(0xFFFF5E3A));
  static const AppModeColor liveCyan = AppModeColor.all(Color(0xFF64D2FF));

  static const AppModeColor liveSurfaceDark = AppModeColor(
    light: Color(0xFF161823),
    dark: Color(0xFF161823),
    sepia: Color(0xFF241A15),
  );

  static const AppModeColor liveBgTop = AppModeColor(
    light: Color(0xFF1E2238),
    dark: Color(0xFF1E2238),
    sepia: Color(0xFF2E221B),
  );

  static const AppModeColor liveBgMid = AppModeColor(
    light: Color(0xFF141624),
    dark: Color(0xFF141624),
    sepia: Color(0xFF221813),
  );

  static const AppModeColor liveBgBottom = AppModeColor(
    light: Color(0xFF0B0D17),
    dark: Color(0xFF0B0D17),
    sepia: Color(0xFF17100D),
  );

  static const AppModeColor liveScaffoldDark = AppModeColor(
    light: Color(0xFF10121D),
    dark: Color(0xFF10121D),
    sepia: Color(0xFF1B1410),
  );

  static const AppModeColor liveCardSelected = AppModeColor(
    light: Color(0xFF2E3244),
    dark: Color(0xFF2E3244),
    sepia: Color(0xFF3E3027),
  );

  static const AppModeColor liveGradientGrayStart = AppModeColor(
    light: Color(0xFF232526),
    dark: Color(0xFF232526),
    sepia: Color(0xFF3A2E27),
  );

  static const AppModeColor liveGradientGrayEnd = AppModeColor(
    light: Color(0xFF414345),
    dark: Color(0xFF414345),
    sepia: Color(0xFF544339),
  );

  static const AppModeColor liveAltBgStart = AppModeColor(
    light: Color(0xFF1F1C2C),
    dark: Color(0xFF1F1C2C),
    sepia: Color(0xFF2C221E),
  );

  static const AppModeColor liveAltBgMid = AppModeColor(
    light: Color(0xFF928DAB),
    dark: Color(0xFF928DAB),
    sepia: Color(0xFF8C7A6B),
  );

  static const AppModeColor liveAltBgEnd = AppModeColor(
    light: Color(0xFF141E30),
    dark: Color(0xFF141E30),
    sepia: Color(0xFF221814),
  );

  static const AppModeColor liveGold = AppModeColor.all(Color(0xFFFFD700));
  static const AppModeColor liveSilver = AppModeColor.all(Color(0xFFC0C0C0));
  static const AppModeColor liveBronze = AppModeColor.all(Color(0xFFCD7F32));
  static const AppModeColor liveTeal = AppModeColor.all(Color(0xFF00C7BE));
  static const AppModeColor liveGlowOrange =
      AppModeColor.all(Color(0xFFFF8C00));

  // ---------------------------------------------------------------------------
  // Profile & Contacts Gradient Tokens
  // ---------------------------------------------------------------------------

  static const AppModeColor profileCoverStart = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF1A3F3E),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor profileCoverMid = AppModeColor(
    light: Color(0xFF4B8B85),
    dark: Color(0xFF2C5C58),
    sepia: Color(0xFF5E8273),
  );

  static const AppModeColor profileCoverEnd = AppModeColor(
    light: Color(0xFF8CAEB8),
    dark: Color(0xFF3F5F69),
    sepia: Color(0xFF8B9A8C),
  );

  static const AppModeColor contactsBannerStart = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF7BC4B8),
    sepia: Color(0xFF3D6B62),
  );

  static const AppModeColor contactsBannerMid = AppModeColor(
    light: Color(0xFF3A7D78),
    dark: Color(0xFF98D4C9),
    sepia: Color(0xFF568378),
  );

  static const AppModeColor contactsBannerEnd = AppModeColor(
    light: Color(0xFF68A89A),
    dark: Color(0xFFB7E0D5),
    sepia: Color(0xFF7FA393),
  );

  static const AppModeColor contactsTabLabel = AppModeColor(
    light: Colors.white,
    dark: Color(0xFF0E3331),
    sepia: Colors.white,
  );

  static const AppModeColor contactsSelectedTabBg = AppModeColor(
    light: Color(0xFF275D5C),
    dark: Color(0xFF7BC4B8),
    sepia: Color(0xFF3D6B62),
  );

  // ---------------------------------------------------------------------------
  // Story & Post Gradients + Gift Gradients + Palettes
  // ---------------------------------------------------------------------------

  static const AppModeColor storySunset1 = AppModeColor.all(Color(0xFF8A2387));
  static const AppModeColor storySunset2 = AppModeColor.all(Color(0xFFE94057));
  static const AppModeColor storySunset3 = AppModeColor.all(Color(0xFFF27121));

  static const AppModeColor storySignature1 =
      AppModeColor.all(Color(0xFFFBAA47));
  static const AppModeColor storySignature2 =
      AppModeColor.all(Color(0xFFD91A46));
  static const AppModeColor storySignature3 =
      AppModeColor.all(Color(0xFFA60F93));

  static const AppModeColor storyMidnight1 =
      AppModeColor.all(Color(0xFF0F0C29));
  static const AppModeColor storyMidnight2 =
      AppModeColor.all(Color(0xFF302B63));
  static const AppModeColor storyMidnight3 =
      AppModeColor.all(Color(0xFF24243E));

  static const AppModeColor storyEmerald1 = AppModeColor.all(Color(0xFF10B981));
  static const AppModeColor storyEmerald2 = AppModeColor.all(Color(0xFF047857));
  static const AppModeColor storyEmerald3 = AppModeColor.all(Color(0xFF064E3B));

  static const AppModeColor storyEmeraldAltEnd =
      AppModeColor.all(Color(0xFF059669));

  static const AppModeColor storyOcean1 = AppModeColor.all(Color(0xFF2193B0));
  static const AppModeColor storyOcean2 = AppModeColor.all(Color(0xFF6DD5ED));

  static const AppModeColor storyLavender1 =
      AppModeColor.all(Color(0xFF654EA3));
  static const AppModeColor storyLavender2 =
      AppModeColor.all(Color(0xFFEAAFC8));

  static const AppModeColor storySolar1 = AppModeColor.all(Color(0xFFFF512F));
  static const AppModeColor storySolar2 = AppModeColor.all(Color(0xFFDD2476));

  static const AppModeColor storyObsidian1 =
      AppModeColor.all(Color(0xFF141418));
  static const AppModeColor storyObsidian2 =
      AppModeColor.all(Color(0xFF0A0A0C));

  static const AppModeColor postCoralStart =
      AppModeColor.all(Color(0xFFFF416C));
  static const AppModeColor postCoralEnd = AppModeColor.all(Color(0xFFFF4B2B));
  static const AppModeColor postMintStart = AppModeColor.all(Color(0xFF11998E));
  static const AppModeColor postMintEnd = AppModeColor.all(Color(0xFF38EF7D));
  static const AppModeColor postPastelStart =
      AppModeColor.all(Color(0xFFB993D6));
  static const AppModeColor postPastelEnd = AppModeColor.all(Color(0xFF8CA6DB));

  static const AppModeColor giftHeartStart =
      AppModeColor.all(Color(0xFFF355A0));
  static const AppModeColor giftHeartEnd = AppModeColor.all(Color(0xFFFF758C));
  static const AppModeColor giftCoffeeStart =
      AppModeColor.all(Color(0xFF8B5A2B));
  static const AppModeColor giftCoffeeEnd = AppModeColor.all(Color(0xFFD4A373));
  static const AppModeColor giftDiamondStart =
      AppModeColor.all(Color(0xFF00C6FF));
  static const AppModeColor giftDiamondEnd =
      AppModeColor.all(Color(0xFF0072FF));
  static const AppModeColor giftFireworkStart =
      AppModeColor.all(Color(0xFFFF9A8B));
  static const AppModeColor giftFireworkEnd =
      AppModeColor.all(Color(0xFFFF6A88));
  static const AppModeColor giftRocketStart =
      AppModeColor.all(Color(0xFF7F00FF));
  static const AppModeColor giftRocketEnd = AppModeColor.all(Color(0xFFE100FF));
  static const AppModeColor giftCrownEnd = AppModeColor.all(Color(0xFFFFA500));

  // Notification badge gradient stops
  static const AppModeColor badgeBlueLight =
      AppModeColor.all(Color(0xFF3B82F6));
  static const AppModeColor badgePinkLight =
      AppModeColor.all(Color(0xFFFF4B72));
  static const AppModeColor badgeMintLight =
      AppModeColor.all(Color(0xFF34D399));
  static const AppModeColor badgeSkyLight = AppModeColor.all(Color(0xFF38BDF8));
  static const AppModeColor badgeSkyDark = AppModeColor.all(Color(0xFF0284C7));
  static const AppModeColor badgeRedLight = AppModeColor.all(Color(0xFFF87171));
  static const AppModeColor badgeRedDark = AppModeColor.all(Color(0xFFDC2626));
  static const AppModeColor badgePurpleLight =
      AppModeColor.all(Color(0xFFA78BFA));
  static const AppModeColor badgeMessengerLight =
      AppModeColor.all(Color(0xFF00B2FF));
  static const AppModeColor badgeMessengerDark =
      AppModeColor.all(Color(0xFF006AFF));
  static const AppModeColor badgeAmberLight =
      AppModeColor.all(Color(0xFFFBBF24));
  static const AppModeColor badgeAmberDark =
      AppModeColor.all(Color(0xFFD97706));
  static const AppModeColor badgeBlueSoft = AppModeColor.all(Color(0xFF60A5FA));

  // ---------------------------------------------------------------------------
  // Shared Palettes (Avatars, Story Text, Floating Hearts, Notifications)
  // ---------------------------------------------------------------------------

  static const List<AppModeColor> avatarPalette = [
    AppModeColor(
      light: Color(0xFF4E8A58),
      dark: Color(0xFF74B37E),
      sepia: Color(0xFF4F7A4D),
    ),
    AppModeColor(
      light: Color(0xFF7E6BB3),
      dark: Color(0xFFA594D6),
      sepia: Color(0xFF7D6782),
    ),
    AppModeColor(
      light: Color(0xFF3A7D78),
      dark: Color(0xFF6BB0AA),
      sepia: Color(0xFF3D6B62),
    ),
    AppModeColor(
      light: Color(0xFFD9826C),
      dark: Color(0xFFE8A391),
      sepia: Color(0xFFB56850),
    ),
    AppModeColor(
      light: Color(0xFF528BC8),
      dark: Color(0xFF7FB0E3),
      sepia: Color(0xFF517A9C),
    ),
  ];

  static const List<AppModeColor> friendAvatarPalette = [
    AppModeColor(
      light: Color(0xFF7E6BB3),
      dark: Color(0xFFA594D6),
      sepia: Color(0xFF7D6782),
    ),
    AppModeColor(
      light: Color(0xFF3A7D78),
      dark: Color(0xFF7BC4B8),
      sepia: Color(0xFF3D6B62),
    ),
    AppModeColor(
      light: Color(0xFF4E8A58),
      dark: Color(0xFF81C28A),
      sepia: Color(0xFF4F7A4D),
    ),
    AppModeColor(
      light: Color(0xFFC99324),
      dark: Color(0xFFE8BA55),
      sepia: Color(0xFFB58425),
    ),
    AppModeColor(
      light: Color(0xFFD66D7E),
      dark: Color(0xFFEA93A2),
      sepia: Color(0xFFB8606E),
    ),
  ];

  static const List<AppModeColor> notificationAvatarPalette = [
    AppModeColor(
      light: Color(0xFF528BC8),
      dark: Color(0xFF7FB0E3),
      sepia: Color(0xFF517A9C),
    ),
    AppModeColor(
      light: Color(0xFFD66D7E),
      dark: Color(0xFFEA93A2),
      sepia: Color(0xFFB8606E),
    ),
    AppModeColor(
      light: Color(0xFF4E8A58),
      dark: Color(0xFF81C28A),
      sepia: Color(0xFF4F7A4D),
    ),
    AppModeColor(
      light: Color(0xFF7E6BB3),
      dark: Color(0xFFA594D6),
      sepia: Color(0xFF7D6782),
    ),
    AppModeColor(
      light: Color(0xFFC99324),
      dark: Color(0xFFE8BA55),
      sepia: Color(0xFFB58425),
    ),
    AppModeColor(
      light: Color(0xFF3A7D78),
      dark: Color(0xFF7BC4B8),
      sepia: Color(0xFF3D6B62),
    ),
    AppModeColor(
      light: Color(0xFFD9826C),
      dark: Color(0xFFE8A391),
      sepia: Color(0xFFB56850),
    ),
    AppModeColor(
      light: Color(0xFF5A9A8F),
      dark: Color(0xFF82C4B8),
      sepia: Color(0xFF4E7A72),
    ),
  ];

  static const List<AppModeColor> storyTextPalette = [
    AppModeColor.all(Colors.white),
    AppModeColor.all(Colors.black),
    AppModeColor.all(Color(0xFFFF2D55)),
    AppModeColor.all(Color(0xFFFF9500)),
    AppModeColor.all(Color(0xFFFFCC00)),
    AppModeColor.all(Color(0xFF34C759)),
    AppModeColor.all(Color(0xFF007AFF)),
    AppModeColor.all(Color(0xFF5856D6)),
    AppModeColor.all(Color(0xFFAF52DE)),
    AppModeColor.all(Color(0xFF00C7BE)),
  ];

  static const List<AppModeColor> floatingHeartPalette = [
    AppModeColor.all(Color(0xFFFF2D55)),
    AppModeColor.all(Color(0xFFFF375F)),
    AppModeColor.all(Color(0xFFFF6482)),
    AppModeColor.all(Color(0xFFFF9500)),
    AppModeColor.all(Color(0xFFFFCC00)),
    AppModeColor.all(Color(0xFFAF52DE)),
    AppModeColor.all(Color(0xFF5856D6)),
    AppModeColor.all(Color(0xFF00C7BE)),
  ];
}
