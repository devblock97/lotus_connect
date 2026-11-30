import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_audio.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_item.dart';
import 'package:lotus_connect/features/chill/domain/entities/create_chill_params.dart';
import 'package:lotus_connect/features/chill/domain/entities/update_chill_params.dart';
import 'package:lotus_connect/features/chill/domain/usecases/create_chill_use_case.dart';
import 'package:lotus_connect/features/chill/domain/usecases/update_chill_use_case.dart';
import 'package:lotus_connect/features/chill/domain/usecases/upload_chill_video_use_case.dart';
import 'package:lotus_connect/features/home/domain/entities/post_media_item.dart';
import 'package:lotus_connect/features/home/presentation/models/story_sticker_item.dart';

/// StateNotifier orchestrating the Facebook Reels-style Create & Edit Chill
/// flow (video selection, studio editing, media upload, and publishing).
class CreateChillNotifier extends StateNotifier<CreateChillState> {
  CreateChillNotifier({
    required UploadChillVideoUseCase uploadChillVideoUseCase,
    required CreateChillUseCase createChillUseCase,
    UpdateChillUseCase? updateChillUseCase,
    void Function(ChillItem created)? onChillCreated,
    void Function(ChillItem updated)? onChillUpdated,
  })  : _uploadChillVideoUseCase = uploadChillVideoUseCase,
        _createChillUseCase = createChillUseCase,
        _updateChillUseCase = updateChillUseCase,
        _onChillCreated = onChillCreated,
        _onChillUpdated = onChillUpdated,
        super(const CreateChillState());

  final UploadChillVideoUseCase _uploadChillVideoUseCase;
  final CreateChillUseCase _createChillUseCase;
  final UpdateChillUseCase? _updateChillUseCase;
  final void Function(ChillItem created)? _onChillCreated;
  final void Function(ChillItem updated)? _onChillUpdated;

  static const int maxTagsCount = 10;
  static const int minTrimDurationMs = 1000;
  static const List<int> recordDurationOptions = [15, 30, 60, 90];
  static const List<double> speedOptions = [0.5, 0.75, 1.0, 1.5, 2.0];

  static final RegExp _hashtagPattern = RegExp(
    r'#([\p{L}\p{N}_]+)',
    unicode: true,
  );

  /// Initializes the flow in edit mode for an existing [ChillItem].
  void initializeForEdit(ChillItem chill) {
    final metadata = chill.metadata ?? const <String, dynamic>{};

    final rawOverlays = metadata['textOverlays'];
    final overlays = <ChillTextOverlay>[];
    if (rawOverlays is List) {
      for (final item in rawOverlays) {
        if (item is Map<String, dynamic>) {
          overlays.add(ChillTextOverlay.fromJson(item));
        }
      }
    }

    final rawStickers = metadata['stickers'];
    final stickers = <StoryStickerItem>[];
    if (rawStickers is List) {
      for (final item in rawStickers) {
        if (item is Map<String, dynamic>) {
          stickers.add(StoryStickerItem.fromJson(item));
        }
      }
    }

    var existingAudio = chill.audio;
    if (existingAudio == null &&
        (chill.audioTitle != null || chill.audioArtist != null)) {
      existingAudio = ChillAudio(
        title: chill.audioTitle ?? 'Original Audio',
        artist: chill.audioArtist,
        audioUrl: chill.audioUrl,
        isOriginal: chill.audioUrl == null,
      );
    }

    final durationMs = (chill.duration * 1000).round();

    state = CreateChillState(
      step: CreateChillStep.publish,
      chillIdToEdit: chill.id,
      existingVideoUrl: chill.videoUrl,
      existingThumbnailUrl: chill.thumbnailUrl,
      videoDurationMs: durationMs,
      videoWidth: chill.width,
      videoHeight: chill.height,
      trimStartMs: (metadata['trimStartMs'] as num?)?.toInt() ?? 0,
      trimEndMs: (metadata['trimEndMs'] as num?)?.toInt() ?? durationMs,
      coverTimeMs: (metadata['coverTimeMs'] as num?)?.toInt() ?? 0,
      playbackSpeed: (metadata['playbackSpeed'] as num?)?.toDouble() ?? 1.0,
      isMuted: metadata['isMuted'] as bool? ?? false,
      selectedFilterId: metadata['filter'] as String? ?? 'none',
      textOverlays: overlays,
      stickers: stickers,
      caption: chill.caption,
      tags: chill.tags
          .map(_sanitizeTag)
          .where((t) => t.isNotEmpty)
          .toSet()
          .toList(),
      visibility: chill.visibility,
      selectedAudio: existingAudio,
      location: metadata['location'] as String?,
      allowComments: metadata['allowComments'] as bool? ?? true,
      allowRemix: metadata['allowRemix'] as bool? ?? true,
    );
  }

  /// Initializes a new Chill configured as a remix of [parent].
  void initializeForRemix(ChillItem parent) {
    final parentAudio = parent.audio ??
        (parent.audioTitle != null
            ? ChillAudio(
                title: parent.audioTitle!,
                artist: parent.audioArtist ??
                    parent.author.fullName ??
                    parent.author.username,
                audioUrl: parent.audioUrl,
                isOriginal: parent.audioUrl == null,
              )
            : null);

    state = state.copyWith(
      remixParentChill: parent,
      selectedAudio: parentAudio,
      clearErrorMessage: true,
    );
  }

  void setStep(CreateChillStep step) {
    state = state.copyWith(step: step, clearErrorMessage: true);
  }

  /// Sets a newly recorded or picked video clip and transitions to Edit Studio.
  void setVideoPath(String path) {
    state = state.copyWith(
      videoPath: path,
      step: CreateChillStep.edit,
      videoDurationMs: 0,
      trimStartMs: 0,
      trimEndMs: 0,
      coverTimeMs: 0,
      clearVideoDimensions: true,
      clearCustomThumbnailPath: true,
      clearErrorMessage: true,
    );
  }

  /// Updates probed video metadata once the video player initializes.
  void setVideoMetadata({
    required int durationMs,
    int? width,
    int? height,
  }) {
    final safeDuration = durationMs < 0 ? 0 : durationMs;
    final hasValidTrim =
        state.trimEndMs > state.trimStartMs && state.trimEndMs <= safeDuration;
    state = state.copyWith(
      videoDurationMs: safeDuration,
      videoWidth: width,
      videoHeight: height,
      trimStartMs: hasValidTrim ? state.trimStartMs : 0,
      trimEndMs: hasValidTrim ? state.trimEndMs : safeDuration,
      coverTimeMs: state.coverTimeMs.clamp(0, safeDuration),
    );
  }

  void clearVideo() {
    state = state.copyWith(
      clearVideoPath: true,
      clearCustomThumbnailPath: true,
      clearVideoDimensions: true,
      videoDurationMs: 0,
      trimStartMs: 0,
      trimEndMs: 0,
      coverTimeMs: 0,
      step: CreateChillStep.capture,
      clearErrorMessage: true,
    );
  }

  void setMaxRecordDuration(int seconds) {
    if (!recordDurationOptions.contains(seconds)) return;
    state = state.copyWith(maxRecordDurationSeconds: seconds);
  }

  void toggleCameraFacing() {
    state = state.copyWith(useFrontCamera: !state.useFrontCamera);
  }

  void setPlaybackSpeed(double speed) {
    final clamped = speed.clamp(0.5, 2.0);
    state = state.copyWith(playbackSpeed: clamped);
  }

  void toggleMute() {
    state = state.copyWith(isMuted: !state.isMuted);
  }

  void setMuted({required bool isMuted}) {
    if (state.isMuted != isMuted) {
      state = state.copyWith(isMuted: isMuted);
    }
  }

  void setFilter(String filterId) {
    state = state.copyWith(selectedFilterId: filterId);
  }

  void setTrimRange(int startMs, int endMs) {
    final maxMs = state.videoDurationMs;
    if (maxMs <= 0) return;

    final clampedStart = startMs.clamp(0, maxMs);
    var clampedEnd = endMs.clamp(clampedStart, maxMs);
    if (clampedEnd - clampedStart < minTrimDurationMs &&
        maxMs >= minTrimDurationMs) {
      if (clampedStart + minTrimDurationMs <= maxMs) {
        clampedEnd = clampedStart + minTrimDurationMs;
      } else {
        clampedEnd = maxMs;
      }
    }

    final adjustedStart = (clampedEnd - clampedStart < minTrimDurationMs &&
            maxMs >= minTrimDurationMs)
        ? (clampedEnd - minTrimDurationMs).clamp(0, maxMs)
        : clampedStart;

    state = state.copyWith(
      trimStartMs: adjustedStart,
      trimEndMs: clampedEnd,
      coverTimeMs: state.coverTimeMs.clamp(adjustedStart, clampedEnd),
    );
  }

  void setCoverTimeMs(int timeMs) {
    final maxMs = state.videoDurationMs > 0 ? state.videoDurationMs : timeMs;
    state = state.copyWith(
      coverTimeMs: timeMs.clamp(0, maxMs),
      clearCustomThumbnailPath: true,
    );
  }

  void setCustomThumbnailPath(String? path) {
    if (path == null || path.isEmpty) {
      state = state.copyWith(clearCustomThumbnailPath: true);
    } else {
      state = state.copyWith(customThumbnailPath: path);
    }
  }

  void addOrUpdateTextOverlay(ChillTextOverlay overlay) {
    final trimmed = overlay.text.trim();
    if (trimmed.isEmpty) {
      removeTextOverlay(overlay.id);
      return;
    }

    final normalized = overlay.copyWith(text: trimmed);
    final index = state.textOverlays.indexWhere((o) => o.id == overlay.id);
    final updated = [...state.textOverlays];
    if (index >= 0) {
      updated[index] = normalized;
    } else {
      updated.add(normalized);
    }
    state = state.copyWith(textOverlays: updated);
  }

  void updateTextOverlayTransform(
    String id, {
    Offset? offset,
    double? scale,
    double? rotation,
  }) {
    final updated = state.textOverlays.map((o) {
      if (o.id == id) {
        return o.copyWith(
          offset: offset ?? o.offset,
          scale: scale ?? o.scale,
          rotation: rotation ?? o.rotation,
        );
      }
      return o;
    }).toList();
    state = state.copyWith(textOverlays: updated);
  }

  void removeTextOverlay(String id) {
    state = state.copyWith(
      textOverlays: state.textOverlays.where((o) => o.id != id).toList(),
    );
  }

  void addSticker(StoryStickerItem sticker) {
    state = state.copyWith(stickers: [...state.stickers, sticker]);
  }

  void updateStickerTransform(
    String stickerId, {
    Offset? offset,
    double? scale,
    double? rotation,
  }) {
    final updated = state.stickers.map((s) {
      if (s.id == stickerId) {
        return s.copyWith(
          offset: offset ?? s.offset,
          scale: scale ?? s.scale,
          rotation: rotation ?? s.rotation,
        );
      }
      return s;
    }).toList();
    state = state.copyWith(stickers: updated);
  }

  void removeSticker(String stickerId) {
    state = state.copyWith(
      stickers: state.stickers.where((s) => s.id != stickerId).toList(),
    );
  }

  void updateCaption(String caption) {
    state = state.copyWith(caption: caption, clearErrorMessage: true);
  }

  void addTag(String rawTag) {
    final clean = _sanitizeTag(rawTag);
    if (clean.isEmpty) return;
    if (state.tags.length >= maxTagsCount) return;
    if (state.tags.contains(clean)) return;
    state = state.copyWith(tags: [...state.tags, clean]);
  }

  void removeTag(String tag) {
    final clean = _sanitizeTag(tag);
    state = state.copyWith(
      tags: state.tags.where((t) => t != clean).toList(),
    );
  }

  void toggleTag(String rawTag) {
    final clean = _sanitizeTag(rawTag);
    if (clean.isEmpty) return;
    if (state.tags.contains(clean)) {
      removeTag(clean);
    } else {
      addTag(clean);
    }
  }

  void setVisibility(String visibility) {
    state = state.copyWith(visibility: visibility);
  }

  void setAudio(ChillAudio? audio) {
    if (audio == null) {
      state = state.copyWith(clearAudio: true);
    } else {
      state = state.copyWith(selectedAudio: audio);
    }
  }

  void setLocation(String? location) {
    if (location == null || location.trim().isEmpty) {
      state = state.copyWith(clearLocation: true);
    } else {
      state = state.copyWith(location: location.trim());
    }
  }

  void setAllowComments({required bool allow}) {
    state = state.copyWith(allowComments: allow);
  }

  void setAllowRemix({required bool allow}) {
    state = state.copyWith(allowRemix: allow);
  }

  /// Extracts unique clean tags from both explicit tag chips and `#hashtags`
  /// typed inside the caption.
  List<String> extractMergedTags() {
    final merged = <String>{};
    for (final tag in state.tags) {
      final clean = _sanitizeTag(tag);
      if (clean.isNotEmpty) merged.add(clean);
    }
    for (final match in _hashtagPattern.allMatches(state.caption)) {
      final group = match.group(1);
      if (group != null) {
        final clean = _sanitizeTag(group);
        if (clean.isNotEmpty) merged.add(clean);
      }
    }
    return merged.take(maxTagsCount).toList();
  }

  Map<String, dynamic> _buildMetadata() {
    return <String, dynamic>{
      'filter': state.selectedFilterId,
      'playbackSpeed': state.playbackSpeed,
      'isMuted': state.isMuted,
      if (state.trimStartMs > 0) 'trimStartMs': state.trimStartMs,
      if (state.trimEndMs > 0 && state.trimEndMs < state.videoDurationMs)
        'trimEndMs': state.trimEndMs,
      if (state.coverTimeMs > 0) 'coverTimeMs': state.coverTimeMs,
      'allowComments': state.allowComments,
      'allowRemix': state.allowRemix,
      if (state.location != null && state.location!.isNotEmpty)
        'location': state.location,
      if (state.textOverlays.isNotEmpty)
        'textOverlays': state.textOverlays.map((o) => o.toJson()).toList(),
      if (state.stickers.isNotEmpty)
        'stickers': state.stickers.map((s) => s.toJson()).toList(),
    };
  }

  /// Uploads optional custom cover thumbnail + video and publishes (or updates)
  /// the Chill on the backend.
  Future<ChillItem?> submitChill() async {
    if (state.isPublishing) return null;

    if (state.isEditMode) {
      return _submitEdit();
    }

    final localVideoPath = state.videoPath;
    if (localVideoPath == null || localVideoPath.isEmpty) {
      state = state.copyWith(
        publishPhase: CreateChillPublishPhase.failure,
        errorMessage: 'Please select or record a video first.',
      );
      return null;
    }

    // Phase 1 (optional): upload custom cover thumbnail
    String? uploadedThumbnailUrl;
    if (state.customThumbnailPath != null &&
        state.customThumbnailPath!.isNotEmpty) {
      state = state.copyWith(
        publishPhase: CreateChillPublishPhase.uploadingThumbnail,
        uploadProgress: 0.05,
        clearErrorMessage: true,
      );
      final thumbResult = await _uploadChillVideoUseCase(
        UploadChillVideoParams(filePath: state.customThumbnailPath!),
      );
      if (!mounted) return null;

      final thumbUrl = thumbResult.fold<String?>(
        (_) => null,
        (res) => res.videoUrl.isNotEmpty ? res.videoUrl : res.thumbnailUrl,
      );
      if (thumbUrl != null && thumbUrl.isNotEmpty) {
        uploadedThumbnailUrl = thumbUrl;
      }
    }

    // Phase 2: upload video clip with live send progress
    state = state.copyWith(
      publishPhase: CreateChillPublishPhase.uploadingVideo,
      uploadProgress: 0.1,
      clearErrorMessage: true,
    );

    final uploadResult = await _uploadChillVideoUseCase(
      UploadChillVideoParams(
        filePath: localVideoPath,
        onSendProgress: (sent, total) {
          if (!mounted || total <= 0) return;
          final fraction = (sent / total).clamp(0.0, 1.0);
          state = state.copyWith(
            uploadProgress: 0.1 + (fraction * 0.75),
          );
        },
      ),
    );
    if (!mounted) return null;

    final uploaded = uploadResult.fold(
      (failure) {
        state = state.copyWith(
          publishPhase: CreateChillPublishPhase.failure,
          errorMessage: failure.message,
        );
        return null;
      },
      (result) => result,
    );

    if (uploaded == null) return null;
    if (uploaded.videoUrl.isEmpty) {
      state = state.copyWith(
        publishPhase: CreateChillPublishPhase.failure,
        errorMessage: 'Uploaded video returned an empty URL.',
      );
      return null;
    }

    // Phase 3: create Chill record
    state = state.copyWith(
      publishPhase: CreateChillPublishPhase.creatingChill,
      uploadProgress: 0.9,
    );

    final effectiveThumb = uploadedThumbnailUrl ?? uploaded.thumbnailUrl;
    final effectiveDuration = state.effectiveDurationSeconds > 0
        ? state.effectiveDurationSeconds
        : (uploaded.duration ?? 0.0);
    final effectiveWidth = state.videoWidth ?? uploaded.width;
    final effectiveHeight = state.videoHeight ?? uploaded.height;
    final effectiveRatio = state.videoWidth != null && state.videoHeight != null
        ? state.aspectRatio
        : (uploaded.aspectRatio ?? state.aspectRatio);
    final trimmedCaption = state.caption.trim();
    final mergedTags = extractMergedTags();
    final metadata = _buildMetadata();

    final params = CreateChillParams(
      videoUrl: uploaded.videoUrl,
      caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
      thumbnailUrl: effectiveThumb,
      audioTitle: state.selectedAudio?.title,
      audioArtist: state.selectedAudio?.artist,
      audioUrl: state.selectedAudio?.audioUrl,
      audio: state.selectedAudio,
      duration: effectiveDuration > 0 ? effectiveDuration : null,
      width: effectiveWidth,
      height: effectiveHeight,
      aspectRatio: effectiveRatio,
      remixParentId: state.remixParentChill?.id,
      tags: mergedTags,
      visibility: state.visibility,
      metadata: metadata,
      mediaItems: [
        PostMediaItem(
          url: uploaded.videoUrl,
          thumbnailUrl: effectiveThumb,
          mimeType: 'video/mp4',
          duration: effectiveDuration > 0 ? effectiveDuration.round() : null,
          width: effectiveWidth,
          height: effectiveHeight,
        ),
      ],
    );

    final createResult = await _createChillUseCase(params);
    if (!mounted) return null;

    return createResult.fold(
      (failure) {
        state = state.copyWith(
          publishPhase: CreateChillPublishPhase.failure,
          errorMessage: failure.message,
        );
        return null;
      },
      (created) {
        state = state.copyWith(
          publishPhase: CreateChillPublishPhase.success,
          uploadProgress: 1,
          createdChill: created,
        );
        _onChillCreated?.call(created);
        return created;
      },
    );
  }

  Future<ChillItem?> _submitEdit() async {
    final updateUseCase = _updateChillUseCase;
    if (updateUseCase == null || state.chillIdToEdit == null) {
      state = state.copyWith(
        publishPhase: CreateChillPublishPhase.failure,
        errorMessage: 'Editing Chills is not available.',
      );
      return null;
    }

    var thumbnailUrl = state.existingThumbnailUrl;
    if (state.customThumbnailPath != null &&
        state.customThumbnailPath!.isNotEmpty) {
      state = state.copyWith(
        publishPhase: CreateChillPublishPhase.uploadingThumbnail,
        uploadProgress: 0.3,
        clearErrorMessage: true,
      );
      final thumbResult = await _uploadChillVideoUseCase(
        UploadChillVideoParams(filePath: state.customThumbnailPath!),
      );
      if (!mounted) return null;

      thumbResult.fold(
        (_) {},
        (res) {
          if (res.videoUrl.isNotEmpty) {
            thumbnailUrl = res.videoUrl;
          } else if (res.thumbnailUrl != null && res.thumbnailUrl!.isNotEmpty) {
            thumbnailUrl = res.thumbnailUrl;
          }
        },
      );
    }

    state = state.copyWith(
      publishPhase: CreateChillPublishPhase.updatingChill,
      uploadProgress: 0.8,
      clearErrorMessage: true,
    );

    final params = UpdateChillParams(
      chillId: state.chillIdToEdit!,
      caption: state.caption.trim(),
      thumbnailUrl: thumbnailUrl,
      audioTitle: state.selectedAudio?.title,
      audioArtist: state.selectedAudio?.artist,
      audioUrl: state.selectedAudio?.audioUrl,
      tags: extractMergedTags(),
      visibility: state.visibility,
      metadata: _buildMetadata(),
    );

    final result = await updateUseCase(params);
    if (!mounted) return null;

    return result.fold(
      (failure) {
        state = state.copyWith(
          publishPhase: CreateChillPublishPhase.failure,
          errorMessage: failure.message,
        );
        return null;
      },
      (updated) {
        state = state.copyWith(
          publishPhase: CreateChillPublishPhase.success,
          uploadProgress: 1,
          createdChill: updated,
        );
        _onChillUpdated?.call(updated);
        return updated;
      },
    );
  }

  void reset() {
    state = const CreateChillState();
  }

  String _sanitizeTag(String raw) {
    return raw
        .trim()
        .replaceAll('#', '')
        .replaceAll(RegExp(r'\s+'), '')
        .toLowerCase();
  }
}
