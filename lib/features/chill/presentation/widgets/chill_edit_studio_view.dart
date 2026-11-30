import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/application/create_chill_notifier.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_overlay_renderer.dart';
import 'package:lotus_connect/features/home/presentation/models/story_filter.dart';
import 'package:lotus_connect/features/home/presentation/widgets/story_draggable_item.dart';
import 'package:lotus_connect/features/home/presentation/widgets/story_trash_bin.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';

enum _EditTrayMode { none, filters, speed, trim }

/// Step 2 of Create Chill: Full-screen Facebook Reels video editor featuring
/// live color filters, speed control, dual-thumb clip trimmer, audio track
/// selection, draggable text overlays & stickers with drag-to-trash removal.
class ChillEditStudioView extends StatefulWidget {
  const ChillEditStudioView({
    required this.state,
    required this.videoController,
    required this.isVideoInitialized,
    required this.isPlaying,
    required this.onBack,
    required this.onTogglePlayPause,
    required this.onOpenAudio,
    required this.onAddOrEditText,
    required this.onOpenStickers,
    required this.onSelectFilter,
    required this.onSelectSpeed,
    required this.onChangeTrimRange,
    required this.onToggleMute,
    required this.onReplaceClip,
    required this.onUpdateTextTransform,
    required this.onRemoveTextOverlay,
    required this.onUpdateStickerTransform,
    required this.onRemoveSticker,
    required this.onNext,
    super.key,
  });

  final CreateChillState state;
  final VideoPlayerController? videoController;
  final bool isVideoInitialized;
  final bool isPlaying;
  final VoidCallback onBack;
  final VoidCallback onTogglePlayPause;
  final VoidCallback onOpenAudio;
  final void Function(ChillTextOverlay? existing) onAddOrEditText;
  final VoidCallback onOpenStickers;
  final ValueChanged<String> onSelectFilter;
  final ValueChanged<double> onSelectSpeed;
  final void Function(int startMs, int endMs) onChangeTrimRange;
  final VoidCallback onToggleMute;
  final VoidCallback onReplaceClip;
  final void Function(
    String id,
    Offset offset,
    double scale,
    double rotation,
  ) onUpdateTextTransform;
  final ValueChanged<String> onRemoveTextOverlay;
  final void Function(
    String id,
    Offset offset,
    double scale,
    double rotation,
  ) onUpdateStickerTransform;
  final ValueChanged<String> onRemoveSticker;
  final VoidCallback onNext;

  @override
  State<ChillEditStudioView> createState() => _ChillEditStudioViewState();
}

class _ChillEditStudioViewState extends State<ChillEditStudioView> {
  _EditTrayMode _trayMode = _EditTrayMode.none;
  bool _isDragging = false;
  bool _isOverTrash = false;
  String? _draggingId;
  bool _draggingIsText = false;

  void _toggleTray(_EditTrayMode mode) {
    HapticFeedback.selectionClick();
    setState(() {
      _trayMode = _trayMode == mode ? _EditTrayMode.none : mode;
    });
  }

  void _checkTrashHover(Offset focalPoint) {
    final size = MediaQuery.of(context).size;
    final trashCenter = Offset(size.width / 2, size.height - 76);
    final overTrash = (focalPoint - trashCenter).distance < 85;
    if (overTrash != _isOverTrash) {
      if (overTrash) {
        HapticFeedback.selectionClick();
      }
      setState(() => _isOverTrash = overTrash);
    }
  }

  void _handleDragEnd() {
    if (_isOverTrash && _draggingId != null) {
      HapticFeedback.mediumImpact();
      if (_draggingIsText) {
        widget.onRemoveTextOverlay(_draggingId!);
      } else {
        widget.onRemoveSticker(_draggingId!);
      }
    }
    setState(() {
      _isDragging = false;
      _isOverTrash = false;
      _draggingId = null;
    });
  }

  String _formatSpeed(double speed) {
    return speed == speed.roundToDouble() ? '${speed.toInt()}x' : '${speed}x';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final state = widget.state;
    final canvasSize = MediaQuery.of(context).size;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final filter = resolveChillFilter(state.selectedFilterId);

    final durationMs = (state.effectiveDurationSeconds * 1000).round();

    return ColoredBox(
      color: AppColor.mediaBackdrop.of(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Full-screen Video Canvas with live ColorFilter
          GestureDetector(
            onTap: widget.onTogglePlayPause,
            behavior: HitTestBehavior.opaque,
            child: _buildVideoCanvas(context, filter),
          ),

          // 2. Center Play Indicator when paused
          if (widget.isVideoInitialized && !widget.isPlaying)
            IgnorePointer(
              child: Center(
                child: Container(
                  padding: AppPadding.lg,
                  decoration: BoxDecoration(
                    color: AppColor.mediaBackdrop
                        .of(context)
                        .withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CupertinoIcons.play_fill,
                    color: AppColor.onMedia.of(context),
                    size: AppSize.iconXxl,
                  ),
                ),
              ),
            ),

          // 3. Interactive Sticker Overlays
          ...state.stickers.map((sticker) {
            return StoryDraggableItem(
              key: ValueKey('chill_sticker_${sticker.id}'),
              offset: sticker.offset,
              scale: sticker.scale,
              rotation: sticker.rotation,
              canvasSize: canvasSize,
              onTap: HapticFeedback.selectionClick,
              onDragStart: () {
                setState(() {
                  _isDragging = true;
                  _draggingId = sticker.id;
                  _draggingIsText = false;
                });
              },
              onDragUpdate: _checkTrashHover,
              onTransformUpdate: (offset, scale, rotation) {
                widget.onUpdateStickerTransform(
                  sticker.id,
                  offset,
                  scale,
                  rotation,
                );
              },
              onDragEnd: _handleDragEnd,
              child: ChillStickerBadgeWidget(sticker: sticker),
            );
          }),

          // 4. Interactive Text Overlays
          ...state.textOverlays.map((overlay) {
            return StoryDraggableItem(
              key: ValueKey('chill_text_${overlay.id}'),
              offset: overlay.offset,
              scale: overlay.scale,
              rotation: overlay.rotation,
              canvasSize: canvasSize,
              onTap: () => widget.onAddOrEditText(overlay),
              onDragStart: () {
                setState(() {
                  _isDragging = true;
                  _draggingId = overlay.id;
                  _draggingIsText = true;
                });
              },
              onDragUpdate: _checkTrashHover,
              onTransformUpdate: (offset, scale, rotation) {
                widget.onUpdateTextTransform(
                  overlay.id,
                  offset,
                  scale,
                  rotation,
                );
              },
              onDragEnd: _handleDragEnd,
              child: ChillTextOverlayWidget(overlay: overlay),
            );
          }),

          // 5. Drag-to-delete Trash Bin
          StoryTrashBin(
            isVisible: _isDragging,
            isOverTrash: _isOverTrash,
          ),

          // 6. Top Bar (Back | Audio Pill | Duration Badge)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _isDragging ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: IgnorePointer(
                ignoring: _isDragging,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColor.mediaScrim87.of(context),
                        AppColor.mediaScrim38.of(context),
                        AppColor.transparent.of(context),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: topPadding + AppSize.sm,
                      left: AppSize.md,
                      right: AppSize.md,
                      bottom: AppSize.lg,
                    ),
                    child: Row(
                      children: [
                        _EditCircleButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: widget.onBack,
                        ),
                        AppGap.hSm,
                        Expanded(
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onOpenAudio();
                              },
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 220),
                                padding: AppPadding.chip,
                                decoration: BoxDecoration(
                                  color: AppColor.mediaBackdrop
                                      .of(context)
                                      .withValues(alpha: 0.55),
                                  borderRadius: AppRadius.full,
                                  border: AppBorder.all(
                                    AppColor.onMedia24.of(context),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      state.isMuted
                                          ? CupertinoIcons.volume_off
                                          : CupertinoIcons.music_note_2,
                                      color: AppColor.onMedia.of(context),
                                      size: AppSize.iconXs,
                                    ),
                                    AppGap.hXs,
                                    Flexible(
                                      child: Text(
                                        state.selectedAudio?.title ??
                                            loc.chillOriginalAudio,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColor.onMedia.of(context),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        AppGap.hSm,
                        if (durationMs > 0)
                          Container(
                            padding: AppPadding.chip,
                            decoration: BoxDecoration(
                              color: AppColor.mediaScrim54.of(context),
                              borderRadius: AppRadius.full,
                            ),
                            child: Text(
                              formatChillDurationMs(durationMs),
                              style: TextStyle(
                                color: AppColor.onMedia.of(context),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: AppSize.iconButtonMd),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 7. Right-Side Vertical Facebook Reels Editing Rail
          Positioned(
            right: AppSize.md,
            top: topPadding + AppSize.giant + AppSize.md,
            child: AnimatedOpacity(
              opacity: _isDragging ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: IgnorePointer(
                ignoring: _isDragging,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _EditRailItem(
                      icon: CupertinoIcons.music_note_2,
                      label: loc.chillAudioTool,
                      isActive: state.selectedAudio != null,
                      onTap: widget.onOpenAudio,
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: Icons.title_rounded,
                      label: loc.chillTextTool,
                      isActive: state.textOverlays.isNotEmpty,
                      onTap: () => widget.onAddOrEditText(null),
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: Icons.auto_awesome_rounded,
                      label: loc.chillEffectsTool,
                      isActive: _trayMode == _EditTrayMode.filters ||
                          state.selectedFilterId != 'none',
                      onTap: () => _toggleTray(_EditTrayMode.filters),
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: CupertinoIcons.smiley,
                      label: loc.stickers,
                      isActive: state.stickers.isNotEmpty,
                      onTap: widget.onOpenStickers,
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: Icons.speed_rounded,
                      label: state.playbackSpeed == 1.0
                          ? loc.chillSpeedTool
                          : _formatSpeed(state.playbackSpeed),
                      isActive: _trayMode == _EditTrayMode.speed ||
                          state.playbackSpeed != 1.0,
                      onTap: () => _toggleTray(_EditTrayMode.speed),
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: Icons.content_cut_rounded,
                      label: loc.chillTrimTool,
                      isActive: _trayMode == _EditTrayMode.trim ||
                          state.trimStartMs > 0 ||
                          (state.trimEndMs > 0 &&
                              state.trimEndMs < state.videoDurationMs),
                      onTap: () => _toggleTray(_EditTrayMode.trim),
                    ),
                    AppGap.vMd,
                    _EditRailItem(
                      icon: state.isMuted
                          ? CupertinoIcons.volume_off
                          : CupertinoIcons.volume_up,
                      label: state.isMuted ? loc.unmute : loc.mute,
                      isActive: state.isMuted,
                      onTap: widget.onToggleMute,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 8. Bottom Inline Tool Tray + Footer Actions (Replace Clip & Next)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedOpacity(
              opacity: _isDragging ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: IgnorePointer(
                ignoring: _isDragging,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColor.mediaScrim87.of(context),
                        AppColor.mediaScrim45.of(context),
                        AppColor.transparent.of(context),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: bottomPadding + AppSize.md,
                      top: AppSize.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_trayMode == _EditTrayMode.filters)
                          _buildFilterTray(context),
                        if (_trayMode == _EditTrayMode.speed)
                          _buildSpeedTray(context),
                        if (_trayMode == _EditTrayMode.trim)
                          _buildTrimTray(context, loc),
                        if (widget.isVideoInitialized &&
                            widget.videoController != null) ...[
                          AppGap.vSm,
                          Padding(
                            padding: AppPadding.hLg,
                            child: ClipRRect(
                              borderRadius: AppRadius.full,
                              child: VideoProgressIndicator(
                                widget.videoController!,
                                allowScrubbing: true,
                                padding: EdgeInsets.zero,
                                colors: VideoProgressColors(
                                  playedColor: AppColor.livePink.of(context),
                                  bufferedColor: AppColor.onMedia30.of(context),
                                  backgroundColor:
                                      AppColor.onMedia12.of(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                        AppGap.vMd,
                        Padding(
                          padding: AppPadding.hLg,
                          child: Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: widget.onReplaceClip,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColor.onMedia.of(context),
                                  backgroundColor: AppColor.mediaBackdrop
                                      .of(context)
                                      .withValues(alpha: 0.45),
                                  side: AppBorder.thin(
                                    AppColor.onMedia24.of(context),
                                  ),
                                  shape: AppBorder.pill(),
                                  padding: AppPadding.buttonCompact,
                                ),
                                icon: const Icon(
                                  Icons.video_library_outlined,
                                  size: AppSize.iconSm,
                                ),
                                label: Text(loc.chillReplaceClip),
                              ),
                              const Spacer(),
                              FilledButton(
                                key: const ValueKey('chill_edit_next_button'),
                                onPressed: widget.onNext,
                                style: FilledButton.styleFrom(
                                  backgroundColor:
                                      AppColor.livePink.of(context),
                                  foregroundColor: AppColor.onMedia.of(context),
                                  padding: AppPadding.button,
                                  shape: AppBorder.pill(),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      loc.chillNextStep,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    AppGap.hXs,
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: AppSize.iconSm,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCanvas(BuildContext context, StoryFilter filter) {
    final controller = widget.videoController;
    if (!widget.isVideoInitialized || controller == null) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColor.onMedia.of(context),
          strokeWidth: AppSize.loaderStrokeWidth,
        ),
      );
    }

    final aspect = controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : (9 / 16);

    Widget video = Center(
      child: AspectRatio(
        aspectRatio: aspect,
        child: VideoPlayer(controller),
      ),
    );

    if (filter.colorFilter != null) {
      video = ColorFiltered(
        colorFilter: filter.colorFilter!,
        child: video,
      );
    }

    return video;
  }

  Widget _buildFilterTray(BuildContext context) {
    return SizedBox(
      height: AppSize.buttonHeightMd,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppPadding.hLg,
        itemCount: kStoryFilters.length,
        separatorBuilder: (_, __) => AppGap.hSm,
        itemBuilder: (context, index) {
          final filter = kStoryFilters[index];
          final isSelected = filter.id == widget.state.selectedFilterId;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onSelectFilter(filter.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: AppPadding.chip,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColor.white.of(context)
                    : AppColor.mediaDarkSurface.of(context),
                borderRadius: AppRadius.full,
                border: AppBorder.all(
                  isSelected
                      ? AppColor.white.of(context)
                      : AppColor.onMedia24.of(context),
                ),
              ),
              child: Text(
                filter.name,
                style: TextStyle(
                  color: isSelected
                      ? AppColor.black.of(context)
                      : AppColor.onMedia.of(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpeedTray(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppPadding.hLg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: CreateChillNotifier.speedOptions.map((speed) {
          final isSelected = (widget.state.playbackSpeed - speed).abs() < 0.01;
          return Padding(
            padding: AppPadding.hXs,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onSelectSpeed(speed);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: AppPadding.chip,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.livePink.of(context)
                      : AppColor.mediaDarkSurface.of(context),
                  borderRadius: AppRadius.full,
                  border: AppBorder.all(
                    isSelected
                        ? AppColor.livePink.of(context)
                        : AppColor.onMedia24.of(context),
                  ),
                ),
                child: Text(
                  _formatSpeed(speed),
                  style: TextStyle(
                    color: AppColor.onMedia.of(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTrimTray(BuildContext context, AppLocalizations loc) {
    final totalMs = widget.state.videoDurationMs;
    if (totalMs <= 0) return AppGap.shrink;

    final start = widget.state.trimStartMs.clamp(0, totalMs).toDouble();
    final end = (widget.state.trimEndMs > widget.state.trimStartMs
            ? widget.state.trimEndMs
            : totalMs)
        .clamp(start.toInt(), totalMs)
        .toDouble();

    return Container(
      margin: AppPadding.hLg,
      padding: AppPadding.cardCompact,
      decoration: BoxDecoration(
        color: AppColor.mediaDarkSurface.of(context).withValues(alpha: 0.92),
        borderRadius: AppRadius.card,
        border: AppBorder.all(AppColor.onMedia12.of(context)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                loc.chillTrimVideoTitle,
                style: TextStyle(
                  color: AppColor.onMedia.of(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${formatChillDurationMs(start.round())} - '
                '${formatChillDurationMs(end.round())}',
                style: TextStyle(
                  color: AppColor.primary.of(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColor.livePink.of(context),
              inactiveTrackColor: AppColor.onMedia24.of(context),
              thumbColor: AppColor.white.of(context),
            ),
            child: RangeSlider(
              values: RangeValues(start, end),
              max: totalMs.toDouble(),
              onChanged: (values) {
                widget.onChangeTrimRange(
                  values.start.round(),
                  values.end.round(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EditCircleButton extends StatelessWidget {
  const _EditCircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
  }
}

class _EditRailItem extends StatelessWidget {
  const _EditRailItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                  ? AppColor.livePink.of(context).withValues(alpha: 0.85)
                  : AppColor.mediaBackdrop.of(context).withValues(alpha: 0.48),
              shape: BoxShape.circle,
              border: AppBorder.all(
                isActive
                    ? AppColor.onMedia.of(context)
                    : AppColor.onMedia24.of(context),
              ),
            ),
            child: Icon(
              icon,
              color: AppColor.onMedia.of(context),
              size: AppSize.iconSm,
            ),
          ),
          AppGap.vXxs,
          Text(
            label,
            style: TextStyle(
              color: AppColor.onMedia.of(context),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: AppColor.mediaScrim87.of(context),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
