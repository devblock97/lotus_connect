import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lotus_connect/core/errors/failure.dart';
import 'package:lotus_connect/features/chill/chill.dart';
import 'package:lotus_connect/features/home/domain/entities/post_author.dart';
import 'package:lotus_connect/features/home/presentation/models/story_sticker_item.dart';
import 'package:mocktail/mocktail.dart';

class _MockUploadChillVideoUseCase extends Mock
    implements UploadChillVideoUseCase {}

class _MockCreateChillUseCase extends Mock implements CreateChillUseCase {}

class _MockUpdateChillUseCase extends Mock implements UpdateChillUseCase {}

void main() {
  late _MockUploadChillVideoUseCase mockUploadUseCase;
  late _MockCreateChillUseCase mockCreateUseCase;
  late _MockUpdateChillUseCase mockUpdateUseCase;
  late List<ChillItem> createdCallbacks;
  late List<ChillItem> updatedCallbacks;
  late CreateChillNotifier notifier;

  final sampleChill = ChillItem(
    id: 'chill_100',
    author: const PostAuthor(
      id: 'user_1',
      username: 'lotus_creator',
      fullName: 'Lotus Creator',
    ),
    videoUrl: 'https://cdn.lotus.io/uploads/reel_100.mp4',
    thumbnailUrl: 'https://cdn.lotus.io/uploads/thumb_100.jpg',
    caption: 'Sunset skate #skate #vibes',
    duration: 18,
    width: 1080,
    height: 1920,
    audioTitle: 'Midnight Lo-Fi',
    audioArtist: 'Lotus Beats',
    tags: const ['skate', 'vibes'],
    createdAt: DateTime(2026, 11, 29),
    metadata: const {
      'filter': 'warm',
      'playbackSpeed': 1.5,
      'isMuted': true,
      'allowComments': false,
      'allowRemix': true,
      'location': 'Da Nang',
    },
  );

  setUpAll(() {
    registerFallbackValue(const UploadChillVideoParams(filePath: ''));
    registerFallbackValue(const CreateChillParams(videoUrl: ''));
    registerFallbackValue(const UpdateChillParams(chillId: ''));
  });

  setUp(() {
    mockUploadUseCase = _MockUploadChillVideoUseCase();
    mockCreateUseCase = _MockCreateChillUseCase();
    mockUpdateUseCase = _MockUpdateChillUseCase();
    createdCallbacks = [];
    updatedCallbacks = [];

    notifier = CreateChillNotifier(
      uploadChillVideoUseCase: mockUploadUseCase,
      createChillUseCase: mockCreateUseCase,
      updateChillUseCase: mockUpdateUseCase,
      onChillCreated: createdCallbacks.add,
      onChillUpdated: updatedCallbacks.add,
    );
  });

  group('ChillTextOverlay serialization', () {
    test('round-trips toJson and fromJson accurately', () {
      const original = ChillTextOverlay(
        id: 'txt_1',
        text: 'Hello Reels!',
        fontFamily: 'BebasNeue',
        textColor: Color(0xFFFF2D55),
        textAlign: TextAlign.left,
        hasHighlight: true,
        offset: Offset(0.3, 0.7),
        scale: 1.4,
        rotation: 0.25,
      );

      final restored = ChillTextOverlay.fromJson(original.toJson());
      expect(restored, original);
    });
  });

  group('CreateChillNotifier studio editing', () {
    test('setVideoPath transitions to edit step and resets trim bounds', () {
      notifier
        ..setVideoPath('/tmp/clip.mp4')
        ..setVideoMetadata(durationMs: 20000, width: 1080, height: 1920);

      expect(notifier.state.step, CreateChillStep.edit);
      expect(notifier.state.videoPath, '/tmp/clip.mp4');
      expect(notifier.state.trimStartMs, 0);
      expect(notifier.state.trimEndMs, 20000);
      expect(notifier.state.aspectRatio, closeTo(9 / 16, 0.001));
    });

    test('setTrimRange enforces minimum 1s window and scales by speed', () {
      notifier
        ..setVideoPath('/tmp/clip.mp4')
        ..setVideoMetadata(durationMs: 15000)
        ..setTrimRange(2000, 12000)
        ..setPlaybackSpeed(2);

      expect(notifier.state.trimStartMs, 2000);
      expect(notifier.state.trimEndMs, 12000);
      expect(notifier.state.effectiveDurationSeconds, closeTo(5.0, 0.01));

      // Narrow range below minimum 1s clamps to at least 1000ms
      notifier.setTrimRange(5000, 5200);
      expect(
        notifier.state.trimEndMs - notifier.state.trimStartMs,
        greaterThanOrEqualTo(CreateChillNotifier.minTrimDurationMs),
      );
    });

    test('manages text overlays and stickers cleanly', () {
      const overlay = ChillTextOverlay(id: 'o1', text: '  Vibe Check  ');
      const sticker = StoryStickerItem(
        id: 's1',
        type: StoryStickerType.emoji,
        text: '🔥',
      );

      notifier
        ..addOrUpdateTextOverlay(overlay)
        ..updateTextOverlayTransform(
          'o1',
          offset: const Offset(0.4, 0.6),
          scale: 1.5,
        )
        ..addSticker(sticker)
        ..updateStickerTransform('s1', rotation: 0.5);

      expect(notifier.state.textOverlays.length, 1);
      expect(notifier.state.textOverlays.first.text, 'Vibe Check');
      expect(notifier.state.textOverlays.first.scale, 1.5);
      expect(notifier.state.stickers.length, 1);
      expect(notifier.state.stickers.first.rotation, 0.5);

      notifier
        ..removeTextOverlay('o1')
        ..removeSticker('s1');
      expect(notifier.state.textOverlays, isEmpty);
      expect(notifier.state.stickers, isEmpty);
    });

    test('extractMergedTags merges explicit chips and caption hashtags', () {
      notifier
        ..addTag('#Travel ')
        ..addTag('CHILL')
        ..addTag('travel') // duplicate
        ..updateCaption('Morning coffee #Coffee #chill #LotusConnect');

      final merged = notifier.extractMergedTags();
      expect(merged, ['travel', 'chill', 'coffee', 'lotusconnect']);
    });
  });

  group('CreateChillNotifier publishing flow', () {
    test('uploads custom thumbnail + video with progress and creates Chill',
        () async {
      notifier
        ..setVideoPath('/tmp/my_reel.mp4')
        ..setVideoMetadata(durationMs: 12000, width: 1080, height: 1920)
        ..setCustomThumbnailPath('/tmp/cover.jpg')
        ..setFilter('vivid')
        ..setPlaybackSpeed(1.5)
        ..setTrimRange(1000, 10000)
        ..setAudio(
          const ChillAudio(
            id: 'preset_1',
            title: 'Midnight Lo-Fi',
            artist: 'Lotus Beats',
            isOriginal: false,
          ),
        )
        ..updateCaption('Night city #neon')
        ..addTag('travel')
        ..setVisibility('friends')
        ..setLocation('Ho Chi Minh City')
        ..setAllowComments(allow: false)
        ..setAllowRemix(allow: true);

      when(() => mockUploadUseCase(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.first as UploadChillVideoParams;
        params.onSendProgress?.call(50, 100);
        if (params.filePath.endsWith('.jpg')) {
          return const Right(
            ChillUploadResult(videoUrl: 'https://cdn.lotus.io/cover.jpg'),
          );
        }
        return const Right(
          ChillUploadResult(
            videoUrl: 'https://cdn.lotus.io/reel.mp4',
            duration: 12,
          ),
        );
      });

      late CreateChillParams capturedParams;
      when(() => mockCreateUseCase(any())).thenAnswer((invocation) async {
        capturedParams =
            invocation.positionalArguments.first as CreateChillParams;
        return Right(sampleChill);
      });

      final created = await notifier.submitChill();

      expect(created, sampleChill);
      expect(notifier.state.publishPhase, CreateChillPublishPhase.success);
      expect(notifier.state.uploadProgress, 1.0);
      expect(createdCallbacks, [sampleChill]);

      expect(capturedParams.videoUrl, 'https://cdn.lotus.io/reel.mp4');
      expect(capturedParams.thumbnailUrl, 'https://cdn.lotus.io/cover.jpg');
      expect(capturedParams.caption, 'Night city #neon');
      expect(capturedParams.tags, ['travel', 'neon']);
      expect(capturedParams.visibility, 'friends');
      expect(capturedParams.audioTitle, 'Midnight Lo-Fi');
      expect(capturedParams.audioArtist, 'Lotus Beats');
      expect(capturedParams.duration, closeTo(6.0, 0.01));
      expect(capturedParams.width, 1080);
      expect(capturedParams.height, 1920);
      expect(capturedParams.metadata?['filter'], 'vivid');
      expect(capturedParams.metadata?['playbackSpeed'], 1.5);
      expect(capturedParams.metadata?['trimStartMs'], 1000);
      expect(capturedParams.metadata?['trimEndMs'], 10000);
      expect(capturedParams.metadata?['allowComments'], isFalse);
      expect(capturedParams.metadata?['location'], 'Ho Chi Minh City');
      expect(capturedParams.mediaItems?.length, 1);
    });

    test('returns null with validation error when no video selected', () async {
      final result = await notifier.submitChill();

      expect(result, isNull);
      expect(notifier.state.publishPhase, CreateChillPublishPhase.failure);
      expect(notifier.state.errorMessage, isNotEmpty);
      verifyNever(() => mockUploadUseCase(any()));
      verifyNever(() => mockCreateUseCase(any()));
    });

    test('surfaces error when video upload fails', () async {
      notifier.setVideoPath('/tmp/broken.mp4');
      when(() => mockUploadUseCase(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('Upload connection dropped')),
      );

      final result = await notifier.submitChill();

      expect(result, isNull);
      expect(notifier.state.publishPhase, CreateChillPublishPhase.failure);
      expect(notifier.state.errorMessage, 'Upload connection dropped');
      verifyNever(() => mockCreateUseCase(any()));
    });

    test('initializeForEdit updates existing Chill without re-uploading video',
        () async {
      notifier
        ..initializeForEdit(sampleChill)
        ..updateCaption('Updated caption #chill')
        ..setVisibility('private');

      expect(notifier.state.isEditMode, isTrue);
      expect(notifier.state.step, CreateChillStep.publish);
      expect(notifier.state.selectedFilterId, 'warm');
      expect(notifier.state.location, 'Da Nang');
      expect(notifier.state.allowComments, isFalse);

      final updatedItem = sampleChill.copyWith(
        caption: 'Updated caption #chill',
        visibility: 'private',
      );
      when(() => mockUpdateUseCase(any())).thenAnswer(
        (_) async => Right(updatedItem),
      );

      final result = await notifier.submitChill();

      expect(result, updatedItem);
      expect(updatedCallbacks, [updatedItem]);
      verifyNever(() => mockUploadUseCase(any()));
      verify(() => mockUpdateUseCase(any())).called(1);
    });

    test('initializeForRemix sets remixParentId and inherits audio', () async {
      notifier
        ..initializeForRemix(sampleChill)
        ..setVideoPath('/tmp/remix_clip.mp4');

      expect(notifier.state.remixParentChill, sampleChill);
      expect(notifier.state.selectedAudio?.title, 'Midnight Lo-Fi');

      when(() => mockUploadUseCase(any())).thenAnswer(
        (_) async => const Right(
          ChillUploadResult(videoUrl: 'https://cdn.lotus.io/remix.mp4'),
        ),
      );

      late CreateChillParams capturedParams;
      when(() => mockCreateUseCase(any())).thenAnswer((invocation) async {
        capturedParams =
            invocation.positionalArguments.first as CreateChillParams;
        return Right(sampleChill.copyWith(id: 'chill_200', isRemix: true));
      });

      final created = await notifier.submitChill();
      expect(created?.isRemix, isTrue);
      expect(capturedParams.remixParentId, 'chill_100');
      expect(capturedParams.audioTitle, 'Midnight Lo-Fi');
    });
  });
}
