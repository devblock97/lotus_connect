import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_audio.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_item.dart';
import 'package:lotus_connect/features/home/presentation/models/story_sticker_item.dart';

/// Multi-step workflow stages matching the Facebook Reels creation experience.
enum CreateChillStep {
  /// Record video with camera or select a clip from device gallery.
  capture,

  /// Full-screen Reels editor (audio, text, filters, stickers, speed,
  /// trim).
  edit,

  /// Share details (cover, caption, hashtags, audience, settings).
  publish,
}

/// Granular progress phase while uploading and publishing a Chill.
enum CreateChillPublishPhase {
  idle,
  uploadingThumbnail,
  uploadingVideo,
  creatingChill,
  updatingChill,
  success,
  failure,
}

/// A styled, draggable text overlay placed on top of a Chill video canvas.
@immutable
class ChillTextOverlay extends Equatable {
  const ChillTextOverlay({
    required this.id,
    required this.text,
    this.fontFamily = 'Inter',
    this.textColor = Colors.white,
    this.textAlign = TextAlign.center,
    this.hasHighlight = false,
    this.offset = const Offset(0.5, 0.45),
    this.scale = 1.0,
    this.rotation = 0.0,
  });

  factory ChillTextOverlay.fromJson(Map<String, dynamic> json) {
    final colorRaw = json['textColor'] as String?;
    var parsedColor = Colors.white;
    if (colorRaw != null && colorRaw.isNotEmpty) {
      final hex = colorRaw.replaceFirst('#', '');
      final fullHex = hex.length == 6 ? 'FF$hex' : hex;
      final value = int.tryParse(fullHex, radix: 16);
      if (value != null) {
        parsedColor = Color(value);
      }
    }

    final alignName = json['textAlign'] as String? ?? 'center';
    final align = TextAlign.values.firstWhere(
      (a) => a.name == alignName,
      orElse: () => TextAlign.center,
    );

    final x = (json['x'] as num?)?.toDouble() ?? 0.5;
    final y = (json['y'] as num?)?.toDouble() ?? 0.45;

    return ChillTextOverlay(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      fontFamily: json['fontFamily'] as String? ?? 'Inter',
      textColor: parsedColor,
      textAlign: align,
      hasHighlight: json['hasHighlight'] as bool? ?? false,
      offset: Offset(x, y),
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final String id;
  final String text;
  final String fontFamily;
  final Color textColor;
  final TextAlign textAlign;
  final bool hasHighlight;
  final Offset offset;
  final double scale;
  final double rotation;

  Map<String, dynamic> toJson() {
    final argbHex = textColor.toARGB32().toRadixString(16).padLeft(8, '0');
    return {
      'id': id,
      'text': text,
      'fontFamily': fontFamily,
      'textColor': '#${argbHex.substring(2).toUpperCase()}',
      'textAlign': textAlign.name,
      'hasHighlight': hasHighlight,
      'x': offset.dx,
      'y': offset.dy,
      'scale': scale,
      'rotation': rotation,
    };
  }

  ChillTextOverlay copyWith({
    String? id,
    String? text,
    String? fontFamily,
    Color? textColor,
    TextAlign? textAlign,
    bool? hasHighlight,
    Offset? offset,
    double? scale,
    double? rotation,
  }) {
    return ChillTextOverlay(
      id: id ?? this.id,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      textColor: textColor ?? this.textColor,
      textAlign: textAlign ?? this.textAlign,
      hasHighlight: hasHighlight ?? this.hasHighlight,
      offset: offset ?? this.offset,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
    );
  }

  @override
  List<Object?> get props => [
        id,
        text,
        fontFamily,
        textColor,
        textAlign,
        hasHighlight,
        offset,
        scale,
        rotation,
      ];
}

/// Immutable state for the Facebook Reels-style Create / Edit Chill flow.
@immutable
class CreateChillState extends Equatable {
  const CreateChillState({
    this.step = CreateChillStep.capture,
    this.videoPath,
    this.existingVideoUrl,
    this.existingThumbnailUrl,
    this.customThumbnailPath,
    this.coverTimeMs = 0,
    this.videoDurationMs = 0,
    this.videoWidth,
    this.videoHeight,
    this.trimStartMs = 0,
    this.trimEndMs = 0,
    this.maxRecordDurationSeconds = 60,
    this.useFrontCamera = false,
    this.playbackSpeed = 1.0,
    this.isMuted = false,
    this.selectedFilterId = 'none',
    this.textOverlays = const [],
    this.stickers = const [],
    this.caption = '',
    this.tags = const [],
    this.visibility = 'public',
    this.selectedAudio,
    this.location,
    this.allowComments = true,
    this.allowRemix = true,
    this.remixParentChill,
    this.chillIdToEdit,
    this.publishPhase = CreateChillPublishPhase.idle,
    this.uploadProgress = 0.0,
    this.errorMessage,
    this.createdChill,
  });

  final CreateChillStep step;
  final String? videoPath;
  final String? existingVideoUrl;
  final String? existingThumbnailUrl;
  final String? customThumbnailPath;
  final int coverTimeMs;
  final int videoDurationMs;
  final int? videoWidth;
  final int? videoHeight;
  final int trimStartMs;
  final int trimEndMs;
  final int maxRecordDurationSeconds;
  final bool useFrontCamera;
  final double playbackSpeed;
  final bool isMuted;
  final String selectedFilterId;
  final List<ChillTextOverlay> textOverlays;
  final List<StoryStickerItem> stickers;
  final String caption;
  final List<String> tags;
  final String visibility;
  final ChillAudio? selectedAudio;
  final String? location;
  final bool allowComments;
  final bool allowRemix;
  final ChillItem? remixParentChill;
  final String? chillIdToEdit;
  final CreateChillPublishPhase publishPhase;
  final double uploadProgress;
  final String? errorMessage;
  final ChillItem? createdChill;

  bool get isEditMode => chillIdToEdit != null && chillIdToEdit!.isNotEmpty;

  bool get hasVideo =>
      (videoPath != null && videoPath!.isNotEmpty) ||
      (existingVideoUrl != null && existingVideoUrl!.isNotEmpty);

  bool get isPublishing =>
      publishPhase == CreateChillPublishPhase.uploadingThumbnail ||
      publishPhase == CreateChillPublishPhase.uploadingVideo ||
      publishPhase == CreateChillPublishPhase.creatingChill ||
      publishPhase == CreateChillPublishPhase.updatingChill;

  bool get canPublish => !isPublishing && (isEditMode || hasVideo);

  bool get hasUnsavedChanges =>
      (videoPath != null && videoPath!.isNotEmpty) ||
      caption.trim().isNotEmpty ||
      tags.isNotEmpty ||
      textOverlays.isNotEmpty ||
      stickers.isNotEmpty ||
      customThumbnailPath != null ||
      selectedAudio != null;

  /// Effective clip duration in seconds, accounting for trim range and speed.
  double get effectiveDurationSeconds {
    final effectiveEnd = trimEndMs > trimStartMs ? trimEndMs : videoDurationMs;
    final rawMs = (effectiveEnd - trimStartMs).clamp(0, videoDurationMs);
    if (rawMs <= 0) return 0;
    final speed = playbackSpeed > 0 ? playbackSpeed : 1.0;
    return (rawMs / 1000.0) / speed;
  }

  /// Resolved aspect ratio (defaults to 9:16 vertical Reel ratio).
  double get aspectRatio {
    if (videoWidth != null && videoHeight != null && videoHeight! > 0) {
      return videoWidth! / videoHeight!;
    }
    return 9 / 16;
  }

  CreateChillState copyWith({
    CreateChillStep? step,
    String? videoPath,
    bool clearVideoPath = false,
    String? existingVideoUrl,
    String? existingThumbnailUrl,
    String? customThumbnailPath,
    bool clearCustomThumbnailPath = false,
    int? coverTimeMs,
    int? videoDurationMs,
    int? videoWidth,
    bool clearVideoDimensions = false,
    int? videoHeight,
    int? trimStartMs,
    int? trimEndMs,
    int? maxRecordDurationSeconds,
    bool? useFrontCamera,
    double? playbackSpeed,
    bool? isMuted,
    String? selectedFilterId,
    List<ChillTextOverlay>? textOverlays,
    List<StoryStickerItem>? stickers,
    String? caption,
    List<String>? tags,
    String? visibility,
    ChillAudio? selectedAudio,
    bool clearAudio = false,
    String? location,
    bool clearLocation = false,
    bool? allowComments,
    bool? allowRemix,
    ChillItem? remixParentChill,
    String? chillIdToEdit,
    CreateChillPublishPhase? publishPhase,
    double? uploadProgress,
    String? errorMessage,
    bool clearErrorMessage = false,
    ChillItem? createdChill,
  }) {
    return CreateChillState(
      step: step ?? this.step,
      videoPath: clearVideoPath ? null : (videoPath ?? this.videoPath),
      existingVideoUrl: existingVideoUrl ?? this.existingVideoUrl,
      existingThumbnailUrl: existingThumbnailUrl ?? this.existingThumbnailUrl,
      customThumbnailPath: clearCustomThumbnailPath
          ? null
          : (customThumbnailPath ?? this.customThumbnailPath),
      coverTimeMs: coverTimeMs ?? this.coverTimeMs,
      videoDurationMs: videoDurationMs ?? this.videoDurationMs,
      videoWidth: clearVideoDimensions ? null : (videoWidth ?? this.videoWidth),
      videoHeight:
          clearVideoDimensions ? null : (videoHeight ?? this.videoHeight),
      trimStartMs: trimStartMs ?? this.trimStartMs,
      trimEndMs: trimEndMs ?? this.trimEndMs,
      maxRecordDurationSeconds:
          maxRecordDurationSeconds ?? this.maxRecordDurationSeconds,
      useFrontCamera: useFrontCamera ?? this.useFrontCamera,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isMuted: isMuted ?? this.isMuted,
      selectedFilterId: selectedFilterId ?? this.selectedFilterId,
      textOverlays: textOverlays ?? this.textOverlays,
      stickers: stickers ?? this.stickers,
      caption: caption ?? this.caption,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
      selectedAudio: clearAudio ? null : (selectedAudio ?? this.selectedAudio),
      location: clearLocation ? null : (location ?? this.location),
      allowComments: allowComments ?? this.allowComments,
      allowRemix: allowRemix ?? this.allowRemix,
      remixParentChill: remixParentChill ?? this.remixParentChill,
      chillIdToEdit: chillIdToEdit ?? this.chillIdToEdit,
      publishPhase: publishPhase ?? this.publishPhase,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      createdChill: createdChill ?? this.createdChill,
    );
  }

  @override
  List<Object?> get props => [
        step,
        videoPath,
        existingVideoUrl,
        existingThumbnailUrl,
        customThumbnailPath,
        coverTimeMs,
        videoDurationMs,
        videoWidth,
        videoHeight,
        trimStartMs,
        trimEndMs,
        maxRecordDurationSeconds,
        useFrontCamera,
        playbackSpeed,
        isMuted,
        selectedFilterId,
        textOverlays,
        stickers,
        caption,
        tags,
        visibility,
        selectedAudio,
        location,
        allowComments,
        allowRemix,
        remixParentChill,
        chillIdToEdit,
        publishPhase,
        uploadProgress,
        errorMessage,
        createdChill,
      ];
}
