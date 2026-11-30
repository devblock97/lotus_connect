import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_overlay_renderer.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Result returned when closing [ChillCoverSheet].
@immutable
class ChillCoverSheetResult {
  const ChillCoverSheetResult({
    required this.coverTimeMs,
    this.customThumbnailPath,
  });

  final int coverTimeMs;
  final String? customThumbnailPath;
}

/// Modal bottom sheet allowing creators to select a video frame or pick a
/// custom gallery photo as their Chill cover thumbnail.
class ChillCoverSheet extends StatefulWidget {
  const ChillCoverSheet({
    required this.initialCoverTimeMs,
    required this.minTimeMs,
    required this.maxTimeMs,
    required this.filterId,
    this.videoController,
    this.initialCustomThumbnailPath,
    super.key,
  });

  final VideoPlayerController? videoController;
  final int initialCoverTimeMs;
  final int minTimeMs;
  final int maxTimeMs;
  final String filterId;
  final String? initialCustomThumbnailPath;

  static Future<ChillCoverSheetResult?> show(
    BuildContext context, {
    required int initialCoverTimeMs,
    required int minTimeMs,
    required int maxTimeMs,
    required String filterId,
    VideoPlayerController? videoController,
    String? initialCustomThumbnailPath,
  }) {
    return showModalBottomSheet<ChillCoverSheetResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ChillCoverSheet(
        videoController: videoController,
        initialCoverTimeMs: initialCoverTimeMs,
        minTimeMs: minTimeMs,
        maxTimeMs: maxTimeMs,
        filterId: filterId,
        initialCustomThumbnailPath: initialCustomThumbnailPath,
      ),
    );
  }

  @override
  State<ChillCoverSheet> createState() => _ChillCoverSheetState();
}

class _ChillCoverSheetState extends State<ChillCoverSheet> {
  final ImagePicker _picker = ImagePicker();
  late double _coverMs;
  String? _customThumbPath;

  @override
  void initState() {
    super.initState();
    final minVal = widget.minTimeMs.toDouble();
    final maxVal = widget.maxTimeMs > widget.minTimeMs
        ? widget.maxTimeMs.toDouble()
        : minVal;
    _coverMs = widget.initialCoverTimeMs.toDouble().clamp(minVal, maxVal);
    _customThumbPath = widget.initialCustomThumbnailPath;

    final controller = widget.videoController;
    if (controller != null && controller.value.isInitialized) {
      unawaited(controller.pause());
      unawaited(controller.seekTo(Duration(milliseconds: _coverMs.round())));
    }
  }

  Future<void> _pickCoverImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1080,
      );
      if (picked != null && mounted) {
        setState(() {
          _customThumbPath = picked.path;
        });
      }
    } on Object catch (e) {
      if (!mounted) return;
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.failedToPickImage(e.toString())),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final filter = resolveChillFilter(widget.filterId);
    final controller = widget.videoController;
    final hasVideoFrame = controller != null && controller.value.isInitialized;
    final canScrub = hasVideoFrame && widget.maxTimeMs > widget.minTimeMs;

    Widget preview;
    if (_customThumbPath != null && _customThumbPath!.isNotEmpty) {
      preview = Image.file(
        File(_customThumbPath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (hasVideoFrame) {
      Widget video = FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width:
              controller.value.size.width > 0 ? controller.value.size.width : 9,
          height: controller.value.size.height > 0
              ? controller.value.size.height
              : 16,
          child: VideoPlayer(controller),
        ),
      );
      if (filter.colorFilter != null) {
        video = ColorFiltered(
          colorFilter: filter.colorFilter!,
          child: video,
        );
      }
      preview = video;
    } else {
      preview = Center(
        child: Icon(
          CupertinoIcons.film,
          color: AppColor.onMedia54.of(context),
          size: AppSize.iconXxl,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColor.mediaDarkSurface.of(context),
        borderRadius: AppRadius.bottomSheetTop,
      ),
      padding: EdgeInsets.only(
        top: AppSize.md,
        left: AppSize.lg,
        right: AppSize.lg,
        bottom: MediaQuery.of(context).padding.bottom + AppSize.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSize.sheetHandleWidth,
            height: AppSize.sheetHandleHeight,
            decoration: BoxDecoration(
              color: AppColor.onMedia24.of(context),
              borderRadius: AppRadius.full,
            ),
          ),
          AppGap.vMd,
          Row(
            children: [
              Text(
                loc.chillSelectCoverTitle,
                style: TextStyle(
                  color: AppColor.onMedia.of(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    ChillCoverSheetResult(
                      coverTimeMs: _coverMs.round(),
                      customThumbnailPath: _customThumbPath,
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColor.primary.of(context),
                  foregroundColor: AppColor.onPrimary.of(context),
                  shape: AppBorder.pill(),
                ),
                child: Text(loc.done),
              ),
            ],
          ),
          AppGap.vLg,

          // 9:16 Cover Preview
          ClipRRect(
            borderRadius: AppRadius.card,
            child: Container(
              width: 156,
              height: 264,
              color: AppColor.mediaBackdrop.of(context),
              child: preview,
            ),
          ),
          AppGap.vLg,

          if (canScrub) ...[
            Text(
              loc.chillSelectFrameHint,
              style: TextStyle(
                color: AppColor.onMedia70.of(context),
                fontSize: 12.5,
              ),
            ),
            AppGap.vXs,
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColor.primary.of(context),
                inactiveTrackColor: AppColor.onMedia24.of(context),
                thumbColor: AppColor.white.of(context),
              ),
              child: Slider(
                value: _coverMs.clamp(
                  widget.minTimeMs.toDouble(),
                  widget.maxTimeMs.toDouble(),
                ),
                min: widget.minTimeMs.toDouble(),
                max: widget.maxTimeMs.toDouble(),
                onChanged: (value) {
                  setState(() {
                    _coverMs = value;
                    _customThumbPath = null;
                  });
                  unawaited(
                    controller.seekTo(Duration(milliseconds: value.round())),
                  );
                },
              ),
            ),
            Text(
              '${formatChillDurationMs(_coverMs.round())} / '
              '${formatChillDurationMs(widget.maxTimeMs)}',
              style: TextStyle(
                color: AppColor.onMedia60.of(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            AppGap.vMd,
          ],

          // Pick Custom Cover Photo From Gallery
          SizedBox(
            width: double.infinity,
            height: AppSize.buttonHeightMd,
            child: OutlinedButton.icon(
              onPressed: _pickCoverImage,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.onMedia.of(context),
                side: AppBorder.thin(AppColor.onMedia24.of(context)),
                shape: AppBorder.rounded(radius: AppSize.radiusButton),
              ),
              icon: const Icon(
                Icons.photo_library_outlined,
                size: AppSize.iconSm,
              ),
              label: Text(loc.chillAddCoverFromGallery),
            ),
          ),
        ],
      ),
    );
  }
}
