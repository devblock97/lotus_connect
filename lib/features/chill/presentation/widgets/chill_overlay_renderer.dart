import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/features/home/presentation/models/story_filter.dart';
import 'package:lotus_connect/features/home/presentation/models/story_sticker_item.dart';

/// Resolves a saved filter ID into a [StoryFilter] definition.
StoryFilter resolveChillFilter(String? filterId) {
  if (filterId == null || filterId.isEmpty || filterId == 'none') {
    return kStoryFilters.first;
  }
  return kStoryFilters.firstWhere(
    (f) => f.id == filterId,
    orElse: () => kStoryFilters.first,
  );
}

/// Formats milliseconds as `m:ss` (e.g. `0:15`, `1:05`).
String formatChillDurationMs(int milliseconds) {
  final safeSeconds = (milliseconds / 1000).round().clamp(0, 35999);
  final mins = safeSeconds ~/ 60;
  final secs = (safeSeconds % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

/// Renders a styled [ChillTextOverlay] consistently in both the Create Chill
/// editor studio and the Chills playback viewer.
class ChillTextOverlayWidget extends StatelessWidget {
  const ChillTextOverlayWidget({
    required this.overlay,
    super.key,
  });

  final ChillTextOverlay overlay;

  @override
  Widget build(BuildContext context) {
    TextStyle base;
    switch (overlay.fontFamily) {
      case 'RobotoMono':
        base = GoogleFonts.robotoMono();
      case 'Caveat':
        base = GoogleFonts.caveat();
      case 'PlayfairDisplay':
        base = GoogleFonts.playfairDisplay();
      case 'BebasNeue':
        base = GoogleFonts.bebasNeue();
      case 'Inter':
      default:
        base = GoogleFonts.inter();
    }

    final isWhiteText = overlay.textColor == Colors.white;
    final effectiveColor =
        overlay.hasHighlight && isWhiteText ? Colors.black : overlay.textColor;

    final style = base.copyWith(
      color: effectiveColor,
      fontSize: overlay.fontFamily == 'Caveat' ? 34 : 26,
      fontWeight: FontWeight.w700,
      letterSpacing: overlay.fontFamily == 'BebasNeue' ? 1.5 : -0.3,
      shadows: overlay.hasHighlight
          ? null
          : const [
              Shadow(
                color: Colors.black54,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
    );

    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding:
          overlay.hasHighlight ? AppPadding.buttonCompact : AppPadding.zero,
      decoration: overlay.hasHighlight
          ? BoxDecoration(
              color: isWhiteText
                  ? AppColor.white.of(context)
                  : AppColor.mediaBackdrop.of(context).withValues(alpha: 0.75),
              borderRadius: AppRadius.md,
            )
          : null,
      child: Text(
        overlay.text,
        textAlign: overlay.textAlign,
        style: style,
      ),
    );
  }
}

/// Renders a [StoryStickerItem] badge consistently in both Create Chill editor
/// and Chills feed viewer.
class ChillStickerBadgeWidget extends StatelessWidget {
  const ChillStickerBadgeWidget({
    required this.sticker,
    super.key,
  });

  final StoryStickerItem sticker;

  @override
  Widget build(BuildContext context) {
    switch (sticker.type) {
      case StoryStickerType.location:
        return Container(
          padding: AppPadding.buttonCompact,
          decoration: BoxDecoration(
            color: AppColor.white.of(context),
            borderRadius: AppRadius.xl,
            boxShadow: [
              BoxShadow(
                color: AppColor.mediaScrim26.of(context),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on,
                color: AppColor.storyDeleteRed.of(context),
                size: AppSize.iconSm,
              ),
              AppGap.hSm,
              Text(
                sticker.text,
                style: TextStyle(
                  color: AppColor.black.of(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      case StoryStickerType.time:
        return Container(
          padding: AppPadding.buttonCompact,
          decoration: BoxDecoration(
            color: AppColor.mediaBackdrop.of(context).withValues(alpha: 0.65),
            borderRadius: AppRadius.xl,
            border: AppBorder.all(AppColor.onMedia30.of(context)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.time,
                color: AppColor.onMedia.of(context),
                size: AppSize.iconXs,
              ),
              AppGap.hSm,
              Text(
                sticker.text,
                style: TextStyle(
                  color: AppColor.onMedia.of(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      case StoryStickerType.mention:
        return Container(
          padding: AppPadding.buttonCompact,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.storyDurationStart.of(context),
                AppColor.storyDurationEnd.of(context),
              ],
            ),
            borderRadius: AppRadius.xl,
          ),
          child: Text(
            sticker.text.startsWith('@') ? sticker.text : '@${sticker.text}',
            style: TextStyle(
              color: AppColor.onMedia.of(context),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        );
      case StoryStickerType.tag:
        return Container(
          padding: AppPadding.buttonCompact,
          decoration: BoxDecoration(
            color: AppColor.white.of(context).withValues(alpha: 0.92),
            borderRadius: AppRadius.xl,
          ),
          child: Text(
            sticker.text.startsWith('#') ? sticker.text : '#${sticker.text}',
            style: TextStyle(
              color: AppColor.black.of(context),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        );
      case StoryStickerType.emoji:
        return Text(
          sticker.text,
          style: TextStyle(
            fontSize: 48,
            shadows: [
              Shadow(
                color: AppColor.mediaScrim45.of(context),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
        );
    }
  }
}
