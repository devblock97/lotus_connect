import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/application/chill_provider.dart';
import 'package:lotus_connect/features/chill/application/create_chill_notifier.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_item.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_audio_sheet.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_capture_view.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_cover_sheet.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_edit_studio_view.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_publish_view.dart';
import 'package:lotus_connect/features/home/presentation/widgets/post_location_sheet.dart';
import 'package:lotus_connect/features/home/presentation/widgets/post_privacy_sheet.dart';
import 'package:lotus_connect/features/home/presentation/widgets/story_sticker_sheet.dart';
import 'package:lotus_connect/features/home/presentation/widgets/story_text_editor_modal.dart';
import 'package:lotus_connect/features/settings/application/settings_notifier.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';

/// Multi-step Facebook Reels-style Chill creator & editor screen.
class CreateChillScreen extends ConsumerStatefulWidget {
  const CreateChillScreen({
    this.initialVideoPath,
    this.chillToEdit,
    this.remixParentChill,
    super.key,
  });

  final String? initialVideoPath;
  final ChillItem? chillToEdit;
  final ChillItem? remixParentChill;

  /// Opens [CreateChillScreen] and resolves to the created or updated
  /// [ChillItem] if the user published successfully.
  static Future<ChillItem?> open(
    BuildContext context, {
    String? initialVideoPath,
    ChillItem? chillToEdit,
    ChillItem? remixParentChill,
  }) {
    return Navigator.of(context).push<ChillItem>(
      MaterialPageRoute<ChillItem>(
        builder: (_) => CreateChillScreen(
          initialVideoPath: initialVideoPath,
          chillToEdit: chillToEdit,
          remixParentChill: remixParentChill,
        ),
      ),
    );
  }

  @override
  ConsumerState<CreateChillScreen> createState() => _CreateChillScreenState();
}

class _CreateChillScreenState extends ConsumerState<CreateChillScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();
  final Uuid _uuid = const Uuid();

  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.chillToEdit != null) {
      _captionController.text = widget.chillToEdit!.caption;
    }

    _captionController.addListener(() {
      ref
          .read(createChillNotifierProvider.notifier)
          .updateCaption(_captionController.text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(createChillNotifierProvider.notifier);
      if (widget.chillToEdit != null) {
        notifier.initializeForEdit(widget.chillToEdit!);
      } else {
        if (widget.remixParentChill != null) {
          notifier.initializeForRemix(widget.remixParentChill!);
        }
        if (widget.initialVideoPath != null &&
            widget.initialVideoPath!.isNotEmpty) {
          notifier.setVideoPath(widget.initialVideoPath!);
          unawaited(_initLocalVideo(widget.initialVideoPath!));
        }
      }
    });
  }

  @override
  void dispose() {
    _captionController.dispose();
    _disposeVideoController();
    super.dispose();
  }

  void _disposeVideoController() {
    final controller = _videoController;
    _videoController = null;
    _isVideoInitialized = false;
    _isPlaying = false;
    if (controller != null) {
      controller.removeListener(_onVideoTick);
      unawaited(controller.dispose().catchError((Object _) {}));
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (!mounted || controller == null || !controller.value.isInitialized) {
      return;
    }

    final state = ref.read(createChillNotifierProvider);
    final posMs = controller.value.position.inMilliseconds;
    final trimStart = state.trimStartMs;
    final trimEnd =
        state.trimEndMs > trimStart ? state.trimEndMs : state.videoDurationMs;

    if (state.step == CreateChillStep.edit &&
        trimEnd > trimStart &&
        posMs >= trimEnd - 80) {
      unawaited(controller.seekTo(Duration(milliseconds: trimStart)));
    }

    if (controller.value.isPlaying != _isPlaying) {
      setState(() {
        _isPlaying = controller.value.isPlaying;
      });
    }
  }

  Future<void> _initLocalVideo(String path) async {
    _disposeVideoController();
    if (mounted) setState(() {});

    final controller = VideoPlayerController.file(File(path));
    _videoController = controller;

    try {
      await controller.initialize();
      if (!mounted || _videoController != controller) {
        await controller.dispose();
        return;
      }

      final state = ref.read(createChillNotifierProvider);
      final durationMs = controller.value.duration.inMilliseconds;
      final size = controller.value.size;

      ref.read(createChillNotifierProvider.notifier).setVideoMetadata(
            durationMs: durationMs,
            width: size.width > 0 ? size.width.round() : null,
            height: size.height > 0 ? size.height.round() : null,
          );

      await controller.setLooping(true);
      await controller.setVolume(state.isMuted ? 0.0 : 1.0);
      await controller.setPlaybackSpeed(state.playbackSpeed);
      controller.addListener(_onVideoTick);

      if (state.step == CreateChillStep.edit) {
        await controller.play();
      }

      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
          _isPlaying = controller.value.isPlaying;
        });
      }
    } on Object catch (_) {
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
          _isPlaying = false;
        });
      }
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    final state = ref.read(createChillNotifierProvider);
    try {
      final picked = await _picker.pickVideo(
        source: source,
        preferredCameraDevice:
            state.useFrontCamera ? CameraDevice.front : CameraDevice.rear,
        maxDuration: Duration(seconds: state.maxRecordDurationSeconds),
      );
      if (picked != null && mounted) {
        ref.read(createChillNotifierProvider.notifier).setVideoPath(
              picked.path,
            );
        await _initLocalVideo(picked.path);
      }
    } on Object catch (e) {
      if (!mounted) return;
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.failedToPickVideo(e.toString())),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showReplaceClipSheet() {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColor.mediaDarkSurface.of(context),
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetTop,
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGap.vSm,
            ListTile(
              leading: Icon(
                Icons.videocam_rounded,
                color: AppColor.livePink.of(context),
              ),
              title: Text(
                loc.chillRecordVideo,
                style: TextStyle(color: AppColor.onMedia.of(context)),
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                unawaited(_pickVideo(ImageSource.camera));
              },
            ),
            ListTile(
              leading: Icon(
                Icons.video_library_rounded,
                color: AppColor.primary.of(context),
              ),
              title: Text(
                loc.chooseFromGallery,
                style: TextStyle(color: AppColor.onMedia.of(context)),
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                unawaited(_pickVideo(ImageSource.gallery));
              },
            ),
            AppGap.vSm,
          ],
        ),
      ),
    );
  }

  Future<void> _openAudioSheet() async {
    final state = ref.read(createChillNotifierProvider);
    final result = await ChillAudioSheet.show(
      context,
      initialAudio: state.selectedAudio,
      initialMuted: state.isMuted,
    );
    if (result == null || !mounted) return;

    ref.read(createChillNotifierProvider.notifier)
      ..setAudio(result.audio)
      ..setMuted(isMuted: result.isMuted);
    unawaited(_videoController?.setVolume(result.isMuted ? 0.0 : 1.0));
  }

  Future<void> _openTextEditor(ChillTextOverlay? existing) async {
    final result = await StoryTextEditorModal.show(
      context,
      initialText: existing?.text ?? '',
      initialFontFamily: existing?.fontFamily ?? 'Inter',
      initialColor: existing?.textColor ?? Colors.white,
      initialAlign: existing?.textAlign ?? TextAlign.center,
      initialHighlight: existing?.hasHighlight ?? false,
    );
    if (result == null || !mounted) return;

    final notifier = ref.read(createChillNotifierProvider.notifier);
    if (result.text.trim().isEmpty) {
      if (existing != null) {
        notifier.removeTextOverlay(existing.id);
      }
      return;
    }

    final overlay = (existing ??
            ChillTextOverlay(
              id: _uuid.v4(),
              text: result.text,
            ))
        .copyWith(
      text: result.text,
      fontFamily: result.fontFamily,
      textColor: result.textColor,
      textAlign: result.textAlign,
      hasHighlight: result.hasHighlight,
    );
    notifier.addOrUpdateTextOverlay(overlay);
  }

  Future<void> _openStickersSheet() async {
    final sticker = await StoryStickerSheet.show(context);
    if (sticker != null && mounted) {
      ref.read(createChillNotifierProvider.notifier).addSticker(sticker);
    }
  }

  Future<void> _openCoverSheet() async {
    final state = ref.read(createChillNotifierProvider);
    final minMs = state.trimStartMs;
    final maxMs = state.trimEndMs > state.trimStartMs
        ? state.trimEndMs
        : state.videoDurationMs;

    final result = await ChillCoverSheet.show(
      context,
      videoController: _videoController,
      initialCoverTimeMs: state.coverTimeMs,
      minTimeMs: minMs,
      maxTimeMs: maxMs,
      filterId: state.selectedFilterId,
      initialCustomThumbnailPath: state.customThumbnailPath,
    );
    if (result == null || !mounted) return;

    final notifier = ref.read(createChillNotifierProvider.notifier);
    if (result.customThumbnailPath != null) {
      notifier.setCustomThumbnailPath(result.customThumbnailPath);
    } else {
      notifier.setCoverTimeMs(result.coverTimeMs);
      unawaited(
        _videoController?.seekTo(Duration(milliseconds: result.coverTimeMs)),
      );
    }
  }

  Future<void> _openAudienceSheet() async {
    final state = ref.read(createChillNotifierProvider);
    final chosen = await PostPrivacySheet.show(context, state.visibility);
    if (chosen != null && mounted) {
      ref.read(createChillNotifierProvider.notifier).setVisibility(chosen);
    }
  }

  Future<void> _openLocationSheet() async {
    final chosen = await PostLocationSheet.show(context);
    if (chosen != null && mounted) {
      ref.read(createChillNotifierProvider.notifier).setLocation(chosen);
    }
  }

  void _cycleSpeed() {
    final state = ref.read(createChillNotifierProvider);
    const options = CreateChillNotifier.speedOptions;
    final idx = options.indexWhere(
      (s) => (s - state.playbackSpeed).abs() < 0.01,
    );
    final next = options[(idx + 1) % options.length];
    _applySpeed(next);
  }

  void _applySpeed(double speed) {
    ref.read(createChillNotifierProvider.notifier).setPlaybackSpeed(speed);
    unawaited(_videoController?.setPlaybackSpeed(speed));
  }

  Future<void> _togglePlayPause() async {
    final controller = _videoController;
    if (controller == null || !_isVideoInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) {
      setState(() => _isPlaying = controller.value.isPlaying);
    }
  }

  void _goToPublishStep() {
    unawaited(_videoController?.pause());
    final state = ref.read(createChillNotifierProvider);
    if (state.coverTimeMs > 0) {
      unawaited(
        _videoController?.seekTo(Duration(milliseconds: state.coverTimeMs)),
      );
    } else if (state.trimStartMs > 0) {
      unawaited(
        _videoController?.seekTo(Duration(milliseconds: state.trimStartMs)),
      );
    }
    ref
        .read(createChillNotifierProvider.notifier)
        .setStep(CreateChillStep.publish);
  }

  void _goBackFromPublish() {
    final state = ref.read(createChillNotifierProvider);
    if (state.isEditMode) {
      unawaited(_handleExit());
      return;
    }
    ref
        .read(createChillNotifierProvider.notifier)
        .setStep(CreateChillStep.edit);
    if (_isVideoInitialized) {
      unawaited(_videoController?.play());
    }
  }

  Future<bool> _confirmDiscard() async {
    final state = ref.read(createChillNotifierProvider);
    if (!state.hasUnsavedChanges) return true;

    final loc = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.chillDiscardTitle),
        content: Text(loc.chillDiscardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(loc.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColor.dangerAccent.of(ctx),
            ),
            child: Text(loc.discard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _handleExit() async {
    final shouldDiscard = await _confirmDiscard();
    if (shouldDiscard && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleSubmit() async {
    unawaited(HapticFeedback.mediumImpact());
    FocusScope.of(context).unfocus();

    final isEdit = ref.read(createChillNotifierProvider).isEditMode;
    final result =
        await ref.read(createChillNotifierProvider.notifier).submitChill();

    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColor.white.of(context),
                size: AppSize.iconSm,
              ),
              AppGap.hSm,
              Expanded(
                child: Text(
                  isEdit ? loc.chillUpdatedSuccess : loc.chillSharedSuccess,
                ),
              ),
            ],
          ),
          backgroundColor: AppColor.success.of(context),
          behavior: SnackBarBehavior.floating,
          shape: AppBorder.rounded(radius: AppSize.radiusMd),
        ),
      );
      Navigator.of(context).pop(result);
    } else {
      final error = ref.read(createChillNotifierProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? loc.chillShareFailed),
          backgroundColor: AppColor.dangerAccent.of(context),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createChillNotifierProvider);
    final notifier = ref.read(createChillNotifierProvider.notifier);
    final serverHost = ref.watch(
      settingsNotifierProvider.select((s) => s.settings.serverHost),
    );

    return PopScope(
      canPop: !state.hasUnsavedChanges &&
          state.step == CreateChillStep.capture &&
          !state.isPublishing,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || state.isPublishing) return;
        if (state.step == CreateChillStep.publish && !state.isEditMode) {
          _goBackFromPublish();
          return;
        }
        await _handleExit();
      },
      child: Scaffold(
        backgroundColor: AppColor.mediaBackdrop.of(context),
        body: Stack(
          fit: StackFit.expand,
          children: [
            switch (state.step) {
              CreateChillStep.capture => ChillCaptureView(
                  state: state,
                  onClose: _handleExit,
                  onRecordVideo: () => _pickVideo(ImageSource.camera),
                  onPickGalleryVideo: () => _pickVideo(ImageSource.gallery),
                  onOpenAudio: _openAudioSheet,
                  onSelectDuration: notifier.setMaxRecordDuration,
                  onCycleSpeed: _cycleSpeed,
                  onFlipCamera: notifier.toggleCameraFacing,
                ),
              CreateChillStep.edit => ChillEditStudioView(
                  state: state,
                  videoController: _videoController,
                  isVideoInitialized: _isVideoInitialized,
                  isPlaying: _isPlaying,
                  onBack: _handleExit,
                  onTogglePlayPause: _togglePlayPause,
                  onOpenAudio: _openAudioSheet,
                  onAddOrEditText: _openTextEditor,
                  onOpenStickers: _openStickersSheet,
                  onSelectFilter: notifier.setFilter,
                  onSelectSpeed: _applySpeed,
                  onChangeTrimRange: (startMs, endMs) {
                    notifier.setTrimRange(startMs, endMs);
                    unawaited(
                      _videoController?.seekTo(Duration(milliseconds: startMs)),
                    );
                  },
                  onToggleMute: () {
                    notifier.toggleMute();
                    final muted = ref.read(createChillNotifierProvider).isMuted;
                    unawaited(_videoController?.setVolume(muted ? 0.0 : 1.0));
                  },
                  onReplaceClip: _showReplaceClipSheet,
                  onUpdateTextTransform: (id, offset, scale, rotation) {
                    notifier.updateTextOverlayTransform(
                      id,
                      offset: offset,
                      scale: scale,
                      rotation: rotation,
                    );
                  },
                  onRemoveTextOverlay: notifier.removeTextOverlay,
                  onUpdateStickerTransform: (id, offset, scale, rotation) {
                    notifier.updateStickerTransform(
                      id,
                      offset: offset,
                      scale: scale,
                      rotation: rotation,
                    );
                  },
                  onRemoveSticker: notifier.removeSticker,
                  onNext: _goToPublishStep,
                ),
              CreateChillStep.publish => ChillPublishView(
                  state: state,
                  captionController: _captionController,
                  serverHost: serverHost,
                  videoController: _videoController,
                  isVideoInitialized: _isVideoInitialized,
                  onBack: _goBackFromPublish,
                  onEditCover: _openCoverSheet,
                  onAddTag: notifier.addTag,
                  onRemoveTag: notifier.removeTag,
                  onToggleTag: notifier.toggleTag,
                  onSelectAudience: _openAudienceSheet,
                  onSelectAudio: _openAudioSheet,
                  onSelectLocation: _openLocationSheet,
                  onClearLocation: () => notifier.setLocation(null),
                  onToggleAllowComments: (v) =>
                      notifier.setAllowComments(allow: v),
                  onToggleAllowRemix: (v) => notifier.setAllowRemix(allow: v),
                  onSubmit: _handleSubmit,
                ),
            },

            // Live Upload & Publishing Progress Overlay
            if (state.isPublishing) _PublishingOverlay(state: state),
          ],
        ),
      ),
    );
  }
}

class _PublishingOverlay extends StatelessWidget {
  const _PublishingOverlay({required this.state});

  final CreateChillState state;

  String _phaseLabel(AppLocalizations loc) {
    final percent = (state.uploadProgress * 100).round().clamp(0, 100);
    return switch (state.publishPhase) {
      CreateChillPublishPhase.uploadingThumbnail => loc.chillUploadingThumbnail,
      CreateChillPublishPhase.uploadingVideo =>
        loc.chillUploadingVideo(percent),
      CreateChillPublishPhase.updatingChill => loc.chillUpdating,
      _ => loc.chillPublishing,
    };
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Container(
      color: AppColor.mediaBackdrop.of(context).withValues(alpha: 0.72),
      alignment: Alignment.center,
      child: Container(
        width: 280,
        padding: AppPadding.xxl,
        decoration: BoxDecoration(
          color: AppColor.surfaceElevated.of(context),
          borderRadius: AppRadius.card,
          boxShadow: [
            BoxShadow(
              color: AppColor.mediaScrim45.of(context),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AppSize.iconXxl,
              height: AppSize.iconXxl,
              child: CircularProgressIndicator(
                value: state.uploadProgress > 0 && state.uploadProgress < 1
                    ? state.uploadProgress
                    : null,
                strokeWidth: AppSize.borderHeavy,
                color: AppColor.primary.of(context),
              ),
            ),
            AppGap.vLg,
            Text(
              _phaseLabel(loc),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.inkPrimary.of(context),
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            AppGap.vMd,
            ClipRRect(
              borderRadius: AppRadius.full,
              child: LinearProgressIndicator(
                value: state.uploadProgress > 0 ? state.uploadProgress : null,
                minHeight: AppSize.progressBarHeight,
                color: AppColor.primary.of(context),
                backgroundColor: AppColor.surfaceMuted.of(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
