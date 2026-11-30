import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_audio.dart';
import 'package:lotus_connect/features/chill/presentation/models/chill_audio_preset.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';

/// Result returned when closing [ChillAudioSheet].
@immutable
class ChillAudioSheetResult {
  const ChillAudioSheetResult({
    required this.isMuted,
    this.audio,
  });

  final ChillAudio? audio;
  final bool isMuted;
}

/// Reels-style audio selector bottom sheet supporting Original Audio, curated
/// Chill soundtracks, custom audio metadata, and original sound mute toggle.
class ChillAudioSheet extends StatefulWidget {
  const ChillAudioSheet({
    required this.initialAudio,
    required this.initialMuted,
    super.key,
  });

  final ChillAudio? initialAudio;
  final bool initialMuted;

  static Future<ChillAudioSheetResult?> show(
    BuildContext context, {
    required ChillAudio? initialAudio,
    required bool initialMuted,
  }) {
    return showModalBottomSheet<ChillAudioSheetResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ChillAudioSheet(
        initialAudio: initialAudio,
        initialMuted: initialMuted,
      ),
    );
  }

  @override
  State<ChillAudioSheet> createState() => _ChillAudioSheetState();
}

class _ChillAudioSheetState extends State<ChillAudioSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customTitleController = TextEditingController();
  final TextEditingController _customArtistController = TextEditingController();

  late ChillAudio? _selectedAudio;
  late bool _isMuted;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedAudio = widget.initialAudio;
    _isMuted = widget.initialMuted;
    if (widget.initialAudio != null &&
        kChillAudioPresets
            .every((p) => p.title != widget.initialAudio!.title)) {
      _customTitleController.text = widget.initialAudio!.title;
      _customArtistController.text = widget.initialAudio!.artist ?? '';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customTitleController.dispose();
    _customArtistController.dispose();
    super.dispose();
  }

  void _complete({ChillAudio? audio, bool clearAudio = false}) {
    final resolved = clearAudio ? null : (audio ?? _selectedAudio);
    Navigator.of(context).pop(
      ChillAudioSheetResult(
        audio: resolved,
        isMuted: _isMuted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final filteredPresets = _query.trim().isEmpty
        ? kChillAudioPresets
        : kChillAudioPresets.where((preset) {
            final q = _query.toLowerCase();
            return preset.title.toLowerCase().contains(q) ||
                preset.artist.toLowerCase().contains(q) ||
                preset.mood.toLowerCase().contains(q);
          }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColor.mediaDarkSurface.of(context),
            borderRadius: AppRadius.bottomSheetTop,
          ),
          padding: EdgeInsets.only(bottom: viewInsets.bottom + bottomPadding),
          child: Column(
            children: [
              AppGap.vMd,
              Container(
                width: AppSize.sheetHandleWidth,
                height: AppSize.sheetHandleHeight,
                decoration: BoxDecoration(
                  color: AppColor.onMedia24.of(context),
                  borderRadius: AppRadius.full,
                ),
              ),
              AppGap.vMd,
              Padding(
                padding: AppPadding.hLg,
                child: Row(
                  children: [
                    Text(
                      loc.chillAudioSheetTitle,
                      style: TextStyle(
                        color: AppColor.onMedia.of(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _complete,
                      child: Text(
                        loc.done,
                        style: TextStyle(
                          color: AppColor.primary.of(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: AppPadding.hLg,
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: TextStyle(
                    color: AppColor.onMedia.of(context),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: loc.chillAudioSearchHint,
                    hintStyle: TextStyle(
                      color: AppColor.onMedia54.of(context),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      CupertinoIcons.search,
                      color: AppColor.onMedia54.of(context),
                      size: AppSize.iconSm,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: AppColor.onMedia54.of(context),
                              size: AppSize.iconSm,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColor.mediaDarkField.of(context),
                    contentPadding: AppPadding.input,
                    border: const OutlineInputBorder(
                      borderRadius: AppRadius.input,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              AppGap.vMd,
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: AppPadding.hLg,
                  children: [
                    // Mute original audio toggle
                    Material(
                      color: AppColor.mediaDarkField.of(context),
                      borderRadius: AppRadius.card,
                      clipBehavior: Clip.antiAlias,
                      child: SwitchListTile(
                        value: _isMuted,
                        onChanged: (val) => setState(() => _isMuted = val),
                        activeThumbColor: AppColor.primary.of(context),
                        secondary: Icon(
                          _isMuted
                              ? CupertinoIcons.volume_off
                              : CupertinoIcons.volume_up,
                          color: AppColor.onMedia.of(context),
                        ),
                        title: Text(
                          loc.chillMuteOriginalAudio,
                          style: TextStyle(
                            color: AppColor.onMedia.of(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    AppGap.vMd,

                    // Original Audio Option
                    _AudioTrackTile(
                      title: loc.chillOriginalAudio,
                      subtitle: loc.chillAudioTool,
                      isSelected: _selectedAudio == null,
                      gradientColors: [
                        AppColor.mediaDarkIconBg.of(context),
                        AppColor.mediaDarkTrack.of(context),
                      ],
                      leadingIcon: CupertinoIcons.mic_fill,
                      onTap: () => _complete(clearAudio: true),
                    ),
                    AppGap.vLg,

                    // Featured Curated Soundtracks
                    Text(
                      loc.chillCuratedTracks,
                      style: TextStyle(
                        color: AppColor.onMedia70.of(context),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    AppGap.vSm,
                    ...filteredPresets.map((preset) {
                      final isSelected = _selectedAudio?.id == preset.id ||
                          _selectedAudio?.title == preset.title;
                      return Padding(
                        padding: AppMargin.listItem,
                        child: _AudioTrackTile(
                          title: preset.title,
                          subtitle: '${preset.artist} · ${preset.mood} · '
                              '${preset.durationLabel}',
                          isSelected: isSelected,
                          gradientColors: [
                            preset.gradientStart.of(context),
                            preset.gradientEnd.of(context),
                          ],
                          leadingIcon: CupertinoIcons.music_note_2,
                          onTap: () => _complete(audio: preset.toChillAudio()),
                        ),
                      );
                    }),

                    AppGap.vMd,
                    // Custom Audio Section
                    Container(
                      padding: AppPadding.card,
                      decoration: BoxDecoration(
                        color: AppColor.mediaDarkField.of(context),
                        borderRadius: AppRadius.card,
                        border: AppBorder.all(
                          AppColor.onMedia12.of(context),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            loc.chillCustomAudioTitle,
                            style: TextStyle(
                              color: AppColor.onMedia.of(context),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          AppGap.vSm,
                          TextField(
                            controller: _customTitleController,
                            style: TextStyle(
                              color: AppColor.onMedia.of(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: loc.chillCustomAudioTitle,
                              hintStyle: TextStyle(
                                color: AppColor.onMedia54.of(context),
                              ),
                              filled: true,
                              fillColor: AppColor.mediaDarkSurface.of(context),
                              contentPadding: AppPadding.input,
                              border: const OutlineInputBorder(
                                borderRadius: AppRadius.input,
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          AppGap.vSm,
                          TextField(
                            controller: _customArtistController,
                            style: TextStyle(
                              color: AppColor.onMedia.of(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: loc.chillCustomAudioArtist,
                              hintStyle: TextStyle(
                                color: AppColor.onMedia54.of(context),
                              ),
                              filled: true,
                              fillColor: AppColor.mediaDarkSurface.of(context),
                              contentPadding: AppPadding.input,
                              border: const OutlineInputBorder(
                                borderRadius: AppRadius.input,
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          AppGap.vMd,
                          FilledButton.icon(
                            onPressed: () {
                              final title = _customTitleController.text.trim();
                              if (title.isEmpty) return;
                              final artist =
                                  _customArtistController.text.trim();
                              _complete(
                                audio: ChillAudio(
                                  title: title,
                                  artist: artist.isNotEmpty ? artist : null,
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColor.primary.of(context),
                              foregroundColor: AppColor.onPrimary.of(context),
                              shape: AppBorder.rounded(
                                radius: AppSize.radiusButton,
                              ),
                            ),
                            icon: const Icon(
                              CupertinoIcons.music_note,
                              size: AppSize.iconSm,
                            ),
                            label: Text(loc.chillApplyCustomAudio),
                          ),
                        ],
                      ),
                    ),
                    AppGap.vXl,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AudioTrackTile extends StatelessWidget {
  const _AudioTrackTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.gradientColors,
    required this.leadingIcon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final List<Color> gradientColors;
  final IconData leadingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColor.liveCardSelected.of(context)
          : AppColor.mediaDarkField.of(context),
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          padding: AppPadding.cardCompact,
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: isSelected
                ? AppBorder.all(
                    AppColor.primary.of(context),
                    width: AppSize.borderMedium,
                  )
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: AppSize.avatarLg,
                height: AppSize.avatarLg,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.md,
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  leadingIcon,
                  color: AppColor.onMedia.of(context),
                  size: AppSize.iconMd,
                ),
              ),
              AppGap.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColor.onMedia.of(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppGap.vXxs,
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColor.onMedia60.of(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              AppGap.hSm,
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isSelected
                    ? AppColor.primary.of(context)
                    : AppColor.onMedia38.of(context),
                size: AppSize.iconMd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
