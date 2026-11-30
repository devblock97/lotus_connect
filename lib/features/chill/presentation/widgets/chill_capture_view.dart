import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/application/create_chill_notifier.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';

/// Step 1 of Create Chill: Facebook Reels-inspired capture & clip selection
/// studio with recording duration presets, speed, audio pre-pick, camera flip,
/// shutter trigger, and gallery upload.
class ChillCaptureView extends StatelessWidget {
  const ChillCaptureView({
    required this.state,
    required this.onClose,
    required this.onRecordVideo,
    required this.onPickGalleryVideo,
    required this.onOpenAudio,
    required this.onSelectDuration,
    required this.onCycleSpeed,
    required this.onFlipCamera,
    super.key,
  });

  final CreateChillState state;
  final VoidCallback onClose;
  final VoidCallback onRecordVideo;
  final VoidCallback onPickGalleryVideo;
  final VoidCallback onOpenAudio;
  final ValueChanged<int> onSelectDuration;
  final VoidCallback onCycleSpeed;
  final VoidCallback onFlipCamera;

  void _cycleDuration() {
    const options = CreateChillNotifier.recordDurationOptions;
    final idx = options.indexOf(state.maxRecordDurationSeconds);
    final next = options[(idx + 1) % options.length];
    onSelectDuration(next);
  }

  String _formatSpeed(double speed) {
    return speed == speed.roundToDouble() ? '${speed.toInt()}x' : '${speed}x';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.liveBgTop.of(context),
            AppColor.liveBgMid.of(context),
            AppColor.liveBgBottom.of(context),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle ambient Reels-style top-right glow
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColor.livePink.of(context).withValues(alpha: 0.22),
                      AppColor.transparent.of(context),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Studio Content
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + AppSize.sm,
              bottom: bottomPadding + AppSize.lg,
            ),
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: AppPadding.hLg,
                  child: Row(
                    children: [
                      _StudioCircleButton(
                        icon: Icons.close_rounded,
                        tooltip: loc.cancel,
                        onTap: onClose,
                      ),
                      AppGap.hMd,
                      Expanded(
                        child: Text(
                          loc.createChill,
                          style: TextStyle(
                            color: AppColor.onMedia.of(context),
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      // Active Audio Pill Shortcut
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onOpenAudio();
                        },
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 168),
                          padding: AppPadding.chip,
                          decoration: BoxDecoration(
                            color: AppColor.mediaBackdrop
                                .of(context)
                                .withValues(alpha: 0.5),
                            borderRadius: AppRadius.full,
                            border: AppBorder.all(
                              AppColor.onMedia24.of(context),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.music_note_2,
                                color: AppColor.onMedia.of(context),
                                size: AppSize.iconXs,
                              ),
                              AppGap.hXs,
                              Flexible(
                                child: Text(
                                  state.selectedAudio?.title ??
                                      loc.chillAudioTool,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColor.onMedia.of(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Remix Banner if remixing an existing Chill
                if (state.remixParentChill != null) ...[
                  AppGap.vMd,
                  Container(
                    margin: AppPadding.hLg,
                    padding: AppPadding.buttonCompact,
                    decoration: BoxDecoration(
                      color: AppColor.liveCardSelected.of(context),
                      borderRadius: AppRadius.lg,
                      border: AppBorder.all(
                        AppColor.primary.of(context).withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.arrow_2_circlepath,
                          color: AppColor.primary.of(context),
                          size: AppSize.iconSm,
                        ),
                        AppGap.hSm,
                        Flexible(
                          child: Text(
                            loc.chillRemixingAuthor(
                              state.remixParentChill!.author.username,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColor.onMedia.of(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Center Hero Stage + Right Vertical Reels Rail
                Expanded(
                  child: Stack(
                    children: [
                      // Center Creation Prompt & Action Cards
                      Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(
                            left: AppSize.xl,
                            right: AppSize.giant + AppSize.md,
                            top: AppSize.lg,
                            bottom: AppSize.lg,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: AppSize.avatarXxl,
                                height: AppSize.avatarXxl,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColor.livePink.of(context),
                                      AppColor.storySunset3.of(context),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColor.livePinkGlow.of(context),
                                      blurRadius: 24,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.video_call_rounded,
                                  color: AppColor.onMedia.of(context),
                                  size: AppSize.iconXl + AppSize.xs,
                                ),
                              ),
                              AppGap.vLg,
                              Text(
                                loc.chillCaptureHeadline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColor.onMedia.of(context),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              AppGap.vSm,
                              Text(
                                loc.chillCaptureSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColor.onMedia70.of(context),
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                              AppGap.vXxl,

                              // Quick Source Cards (Record + Gallery)
                              Row(
                                children: [
                                  Expanded(
                                    child: _CaptureSourceCard(
                                      icon: CupertinoIcons.videocam_fill,
                                      title: loc.chillRecordVideo,
                                      subtitle: loc.chillRecordUpTo(
                                        state.maxRecordDurationSeconds,
                                      ),
                                      accentColors: [
                                        AppColor.livePink.of(context),
                                        AppColor.liveCoral.of(context),
                                      ],
                                      onTap: onRecordVideo,
                                    ),
                                  ),
                                  AppGap.hMd,
                                  Expanded(
                                    child: _CaptureSourceCard(
                                      icon: Icons.video_library_rounded,
                                      title: loc.chillGalleryUpload,
                                      subtitle: loc.chooseFromGallery,
                                      accentColors: [
                                        AppColor.storyOcean1.of(context),
                                        AppColor.storyOcean2.of(context),
                                      ],
                                      onTap: onPickGalleryVideo,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Right-Side Facebook Reels Quick Setup Rail
                      Positioned(
                        right: AppSize.md,
                        top: AppSize.xl,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CaptureRailTool(
                              icon: CupertinoIcons.music_note_2,
                              label: loc.chillAudioTool,
                              isActive: state.selectedAudio != null,
                              onTap: onOpenAudio,
                            ),
                            AppGap.vLg,
                            _CaptureRailTool(
                              icon: CupertinoIcons.timer,
                              label: '${state.maxRecordDurationSeconds}s',
                              tooltip: loc.chillDurationLabel,
                              isActive: true,
                              onTap: _cycleDuration,
                            ),
                            AppGap.vLg,
                            _CaptureRailTool(
                              icon: Icons.speed_rounded,
                              label: _formatSpeed(state.playbackSpeed),
                              tooltip: loc.chillSpeedTool,
                              isActive: state.playbackSpeed != 1.0,
                              onTap: onCycleSpeed,
                            ),
                            AppGap.vLg,
                            _CaptureRailTool(
                              icon: Icons.flip_camera_ios_rounded,
                              label: loc.chillFlipCamera,
                              isActive: state.useFrontCamera,
                              onTap: onFlipCamera,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Duration Selector Strip (15s / 30s / 60s / 90s)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: AppPadding.hLg,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: CreateChillNotifier.recordDurationOptions
                        .map((seconds) {
                      final isSelected =
                          state.maxRecordDurationSeconds == seconds;
                      return Padding(
                        padding: AppPadding.hXs,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onSelectDuration(seconds);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: AppPadding.chip,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.white.of(context)
                                  : AppColor.onMedia12.of(context),
                              borderRadius: AppRadius.full,
                            ),
                            child: Text(
                              '${seconds}s',
                              style: TextStyle(
                                color: isSelected
                                    ? AppColor.black.of(context)
                                    : AppColor.onMedia.of(context),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                AppGap.vLg,

                // Bottom Reels Shutter Dock (Gallery | Record Shutter | Flip)
                Padding(
                  padding: AppPadding.hXxl,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Gallery Square Shortcut
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onPickGalleryVideo();
                        },
                        child: Container(
                          width: AppSize.buttonHeightLg,
                          height: AppSize.buttonHeightLg,
                          decoration: BoxDecoration(
                            color: AppColor.mediaDarkField.of(context),
                            borderRadius: AppRadius.md,
                            border: AppBorder.all(
                              AppColor.onMedia38.of(context),
                              width: AppSize.borderMedium,
                            ),
                          ),
                          child: Icon(
                            Icons.photo_library_rounded,
                            color: AppColor.onMedia.of(context),
                            size: AppSize.iconMd,
                          ),
                        ),
                      ),

                      // Iconic Facebook Reels Shutter Button
                      GestureDetector(
                        key: const ValueKey('chill_record_shutter_button'),
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onRecordVideo();
                        },
                        child: Container(
                          width: 78,
                          height: 78,
                          padding: AppPadding.xs,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: AppBorder.all(
                              AppColor.onMedia.of(context),
                              width: 4,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColor.livePink.of(context),
                                  AppColor.liveOrange.of(context),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Icon(
                              CupertinoIcons.videocam_fill,
                              color: AppColor.onMedia.of(context),
                              size: AppSize.iconLg,
                            ),
                          ),
                        ),
                      ),

                      // Camera Flip Shortcut
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onFlipCamera();
                        },
                        child: Container(
                          width: AppSize.buttonHeightLg,
                          height: AppSize.buttonHeightLg,
                          decoration: BoxDecoration(
                            color: state.useFrontCamera
                                ? AppColor.primary
                                    .of(context)
                                    .withValues(alpha: 0.25)
                                : AppColor.mediaDarkField.of(context),
                            shape: BoxShape.circle,
                            border: AppBorder.all(
                              state.useFrontCamera
                                  ? AppColor.primary.of(context)
                                  : AppColor.onMedia24.of(context),
                            ),
                          ),
                          child: Icon(
                            Icons.flip_camera_ios_rounded,
                            color: AppColor.onMedia.of(context),
                            size: AppSize.iconMd,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureSourceCard extends StatelessWidget {
  const _CaptureSourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> accentColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.mediaDarkSurface.of(context).withValues(alpha: 0.85),
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          padding: AppPadding.card,
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: AppBorder.all(AppColor.onMedia12.of(context)),
          ),
          child: Column(
            children: [
              Container(
                width: AppSize.buttonHeightMd,
                height: AppSize.buttonHeightMd,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: accentColors),
                ),
                child: Icon(
                  icon,
                  color: AppColor.onMedia.of(context),
                  size: AppSize.iconMd,
                ),
              ),
              AppGap.vMd,
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.onMedia.of(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              AppGap.vXxs,
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.onMedia60.of(context),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptureRailTool extends StatelessWidget {
  const _CaptureRailTool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final child = GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSize.iconButtonMd,
            height: AppSize.iconButtonMd,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColor.primary.of(context).withValues(alpha: 0.3)
                  : AppColor.mediaBackdrop.of(context).withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: AppBorder.all(
                isActive
                    ? AppColor.primary.of(context)
                    : AppColor.onMedia24.of(context),
              ),
            ),
            child: Icon(
              icon,
              color: AppColor.onMedia.of(context),
              size: AppSize.iconSm,
            ),
          ),
          AppGap.vXs,
          Text(
            label,
            style: TextStyle(
              color: AppColor.onMedia.of(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip, child: child);
    }
    return child;
  }
}

class _StudioCircleButton extends StatelessWidget {
  const _StudioCircleButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSize.iconButtonMd,
        height: AppSize.iconButtonMd,
        decoration: BoxDecoration(
          color: AppColor.mediaBackdrop.of(context).withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: AppColor.onMedia.of(context),
          size: AppSize.iconSm,
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }
}
