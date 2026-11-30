import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lotus_connect/features/chill/chill.dart';
import 'package:lotus_connect/features/home/domain/entities/post_author.dart';
import 'package:lotus_connect/features/settings/application/settings_notifier.dart';
import 'package:lotus_connect/features/settings/domain/entities/app_settings.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockUploadChillVideoUseCase extends Mock
    implements UploadChillVideoUseCase {}

class _MockCreateChillUseCase extends Mock implements CreateChillUseCase {}

class _MockUpdateChillUseCase extends Mock implements UpdateChillUseCase {}

class _MockGetChillFeedUseCase extends Mock implements GetChillFeedUseCase {}

class _MockToggleLikeChillUseCase extends Mock
    implements ToggleLikeChillUseCase {}

class _FakeSettingsNotifier extends StateNotifier<SettingsState>
    implements SettingsNotifier {
  _FakeSettingsNotifier([AppSettings settings = const AppSettings()])
      : super(SettingsState(settings: settings));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockUploadChillVideoUseCase mockUpload;
  late _MockCreateChillUseCase mockCreate;
  late _MockUpdateChillUseCase mockUpdate;

  const sampleSettings = AppSettings(
    userId: 'user_1',
    username: 'lotus_user',
    fullName: 'Lotus User',
  );

  final sampleChill = ChillItem(
    id: 'chill_edit_1',
    author: const PostAuthor(
      id: 'user_1',
      username: 'lotus_user',
      fullName: 'Lotus User',
    ),
    videoUrl: '',
    caption: 'My weekend chill #weekend',
    tags: const ['weekend'],
    duration: 15,
    createdAt: DateTime(2026, 11, 29),
  );

  setUpAll(() {
    registerFallbackValue(const UploadChillVideoParams(filePath: ''));
    registerFallbackValue(const CreateChillParams(videoUrl: ''));
    registerFallbackValue(const UpdateChillParams(chillId: ''));
    registerFallbackValue(const GetChillFeedParams());
    registerFallbackValue(
      const ToggleLikeChillParams(chillId: '', isLiked: true),
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return null;
    });
  });

  setUp(() {
    mockUpload = _MockUploadChillVideoUseCase();
    mockCreate = _MockCreateChillUseCase();
    mockUpdate = _MockUpdateChillUseCase();
  });

  void setupPhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2100);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  CreateChillNotifier buildNotifier({CreateChillState? seedState}) {
    final notifier = CreateChillNotifier(
      uploadChillVideoUseCase: mockUpload,
      createChillUseCase: mockCreate,
      updateChillUseCase: mockUpdate,
    );
    if (seedState != null) {
      notifier.state = seedState;
    }
    return notifier;
  }

  Widget wrapScreen({
    required Widget child,
    required CreateChillNotifier notifier,
    Locale locale = const Locale('en'),
  }) {
    return ProviderScope(
      overrides: [
        settingsNotifierProvider.overrideWith(
          (_) => _FakeSettingsNotifier(sampleSettings),
        ),
        createChillNotifierProvider.overrideWith((_) => notifier),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('CreateChillScreen - Capture Step & Localization', () {
    testWidgets('renders Reels capture studio in English, VI, JA, and ZH',
        (tester) async {
      setupPhoneViewport(tester);

      // English
      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: buildNotifier(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create Chill'), findsOneWidget);
      expect(find.text('Create a short video'), findsOneWidget);
      expect(find.text('Record video'), findsOneWidget);
      expect(find.text('Upload clip'), findsOneWidget);
      expect(find.text('Up to 60s'), findsOneWidget);

      // Tap 30s pill updates recording duration
      await tester.tap(find.text('30s'));
      await tester.pumpAndSettle();
      expect(find.text('Up to 30s'), findsOneWidget);

      // Vietnamese
      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: buildNotifier(),
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tạo Chill'), findsOneWidget);
      expect(find.text('Quay video'), findsOneWidget);
      expect(find.text('Tải clip lên'), findsOneWidget);

      // Japanese
      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: buildNotifier(),
          locale: const Locale('ja'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chillを作成'), findsOneWidget);
      expect(find.text('動画を録画'), findsOneWidget);

      // Chinese
      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: buildNotifier(),
          locale: const Locale('zh'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('创建 Chill'), findsOneWidget);
      expect(find.text('录制视频'), findsOneWidget);
    });

    testWidgets('shows remix banner when remixParentChill is supplied',
        (tester) async {
      setupPhoneViewport(tester);

      await tester.pumpWidget(
        wrapScreen(
          child: CreateChillScreen(remixParentChill: sampleChill),
          notifier: buildNotifier(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Remixing @lotus_user'), findsOneWidget);
    });
  });

  group('CreateChillScreen - Edit Studio & Tool Trays', () {
    testWidgets('displays editing rail, filter/speed/trim trays, and Next CTA',
        (tester) async {
      setupPhoneViewport(tester);

      final notifier = buildNotifier(
        seedState: const CreateChillState(
          step: CreateChillStep.edit,
          videoPath: '/tmp/sample.mp4',
          videoDurationMs: 15000,
          trimEndMs: 15000,
        ),
      );

      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: notifier,
        ),
      );
      await tester.pump();

      expect(find.text('Original Audio'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Text'), findsOneWidget);
      expect(find.text('Effects'), findsOneWidget);
      expect(find.text('Stickers'), findsOneWidget);
      expect(find.text('Speed'), findsOneWidget);
      expect(find.text('Trim'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      // Open Effects tray and pick Tokyo filter
      await tester.tap(find.text('Effects'));
      await tester.pump();
      expect(find.text('Tokyo'), findsOneWidget);
      await tester.tap(find.text('Tokyo'));
      await tester.pump();
      expect(notifier.state.selectedFilterId, 'vivid');

      // Open Speed tray and pick 1.5x
      await tester.tap(find.text('Speed'));
      await tester.pump();
      expect(find.text('1.5x'), findsOneWidget);
      await tester.tap(find.text('1.5x'));
      await tester.pump();
      expect(notifier.state.playbackSpeed, 1.5);

      // Open Trim tray
      await tester.tap(find.text('Trim'));
      await tester.pump();
      expect(find.text('Trim clip'), findsOneWidget);

      // Advance to Publish step
      await tester.tap(find.byKey(const ValueKey('chill_edit_next_button')));
      await tester.pumpAndSettle();
      expect(notifier.state.step, CreateChillStep.publish);
      expect(find.text('New Chill'), findsOneWidget);
    });
  });

  group('CreateChillScreen - Publish Details & Edit Mode', () {
    testWidgets('manages caption, tags, topics, switches, and audio sheet',
        (tester) async {
      setupPhoneViewport(tester);

      final notifier = buildNotifier(
        seedState: const CreateChillState(
          step: CreateChillStep.publish,
          videoPath: '/tmp/sample.mp4',
          videoDurationMs: 12000,
          trimEndMs: 12000,
        ),
      );

      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: notifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New Chill'), findsOneWidget);
      expect(find.text('Edit cover'), findsOneWidget);
      expect(find.text('Hashtags & Topics'), findsOneWidget);
      expect(find.text('Who can see this Chill?'), findsOneWidget);
      expect(find.text('Share Now'), findsOneWidget);

      // Enter caption
      await tester.enterText(
        find.byKey(const ValueKey('chill_caption_field')),
        'Golden sunset vibes #sunset',
      );
      expect(notifier.state.caption, 'Golden sunset vibes #sunset');

      // Add custom tag via input + button
      await tester.enterText(
        find.byKey(const ValueKey('chill_tag_input_field')),
        'ocean',
      );
      await tester.tap(find.byKey(const ValueKey('chill_add_tag_button')));
      await tester.pumpAndSettle();
      expect(notifier.state.tags, contains('ocean'));

      // Toggle suggested topic chip
      await tester.tap(find.text('#chill'));
      await tester.pumpAndSettle();
      expect(notifier.state.tags, contains('chill'));

      // Open audio sheet and select Midnight Lo-Fi
      await tester.ensureVisible(find.text('Original Audio'));
      await tester.tap(find.text('Original Audio'));
      await tester.pumpAndSettle();
      expect(find.text('Add audio'), findsOneWidget);
      await tester.tap(find.text('Midnight Lo-Fi'));
      await tester.pumpAndSettle();
      expect(notifier.state.selectedAudio?.title, 'Midnight Lo-Fi');
    });

    testWidgets('opens directly in Edit Chill mode when chillToEdit is passed',
        (tester) async {
      setupPhoneViewport(tester);

      final notifier = buildNotifier();

      await tester.pumpWidget(
        wrapScreen(
          child: CreateChillScreen(chillToEdit: sampleChill),
          notifier: notifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Chill'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.text('My weekend chill #weekend'), findsOneWidget);
    });

    testWidgets('renders upload progress overlay while publishing',
        (tester) async {
      setupPhoneViewport(tester);

      final notifier = buildNotifier(
        seedState: const CreateChillState(
          step: CreateChillStep.publish,
          videoPath: '/tmp/sample.mp4',
          publishPhase: CreateChillPublishPhase.uploadingVideo,
          uploadProgress: 0.56,
        ),
      );

      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: notifier,
        ),
      );
      await tester.pump();

      expect(find.text('Uploading video (56%)...'), findsOneWidget);
    });

    testWidgets('shows localized discard confirmation when closing with draft',
        (tester) async {
      setupPhoneViewport(tester);

      final notifier = buildNotifier(
        seedState: const CreateChillState(
          caption: 'Unsaved reel caption',
        ),
      );

      await tester.pumpWidget(
        wrapScreen(
          child: const CreateChillScreen(),
          notifier: notifier,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Hủy Chill?'), findsOneWidget);
      expect(find.text('Tiếp tục chỉnh sửa'), findsOneWidget);
      expect(find.text('Hủy bỏ'), findsOneWidget);
    });
  });

  group('ChillViewerScreen - Create Chill Entry Points', () {
    testWidgets('shows top-bar and empty-state Create Chill buttons',
        (tester) async {
      setupPhoneViewport(tester);
      final mockFeed = _MockGetChillFeedUseCase();
      final mockLike = _MockToggleLikeChillUseCase();
      when(() => mockFeed(any())).thenAnswer((_) async => const Right([]));

      final chillNotifier = ChillNotifier(
        getChillFeedUseCase: mockFeed,
        toggleLikeChillUseCase: mockLike,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chillNotifierProvider.overrideWith((_) => chillNotifier),
            settingsNotifierProvider.overrideWith(
              (_) => _FakeSettingsNotifier(sampleSettings),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ChillViewerScreen(isModal: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('chill_top_create_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('chill_empty_create_button')),
        findsOneWidget,
      );
      expect(find.byIcon(CupertinoIcons.camera_fill), findsOneWidget);
      expect(find.text('Create Chill'), findsOneWidget);
    });
  });
}
