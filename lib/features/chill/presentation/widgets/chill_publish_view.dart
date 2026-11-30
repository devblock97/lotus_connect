import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/app/theme/app_size.dart';
import 'package:lotus_connect/core/utils/media_url_normalizer.dart';
import 'package:lotus_connect/features/chill/application/create_chill_state.dart';
import 'package:lotus_connect/features/chill/presentation/models/chill_audio_preset.dart';
import 'package:lotus_connect/features/chill/presentation/widgets/chill_overlay_renderer.dart';
import 'package:lotus_connect/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Step 3 of Create Chill: Facebook Reels-style "New Chill" / "Edit Chill"
/// share details screen with cover preview, caption & hashtag composer,
/// suggested topics, audience selector, audio & location rows, and switches.
class ChillPublishView extends StatefulWidget {
  const ChillPublishView({
    required this.state,
    required this.captionController,
    required this.serverHost,
    required this.onBack,
    required this.onEditCover,
    required this.onAddTag,
    required this.onRemoveTag,
    required this.onToggleTag,
    required this.onSelectAudience,
    required this.onSelectAudio,
    required this.onSelectLocation,
    required this.onClearLocation,
    required this.onToggleAllowComments,
    required this.onToggleAllowRemix,
    required this.onSubmit,
    this.videoController,
    this.isVideoInitialized = false,
    super.key,
  });

  final CreateChillState state;
  final TextEditingController captionController;
  final String serverHost;
  final VideoPlayerController? videoController;
  final bool isVideoInitialized;
  final VoidCallback onBack;
  final VoidCallback onEditCover;
  final ValueChanged<String> onAddTag;
  final ValueChanged<String> onRemoveTag;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onSelectAudience;
  final VoidCallback onSelectAudio;
  final VoidCallback onSelectLocation;
  final VoidCallback onClearLocation;
  final ValueChanged<bool> onToggleAllowComments;
  final ValueChanged<bool> onToggleAllowRemix;
  final VoidCallback onSubmit;

  @override
  State<ChillPublishView> createState() => _ChillPublishViewState();
}

class _ChillPublishViewState extends State<ChillPublishView> {
  final TextEditingController _tagInputController = TextEditingController();

  @override
  void dispose() {
    _tagInputController.dispose();
    super.dispose();
  }

  void _commitTagInput() {
    final value = _tagInputController.text.trim();
    if (value.isEmpty) return;
    widget.onAddTag(value);
    _tagInputController.clear();
  }

  void _insertTokenIntoCaption(String token) {
    final controller = widget.captionController;
    final current = controller.text;
    final spacer =
        current.isEmpty || current.endsWith(' ') || current.endsWith('\n')
            ? ''
            : ' ';
    final updated = '$current$spacer$token';
    controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
  }

  IconData _visibilityIcon(String visibility) {
    switch (visibility) {
      case 'friends':
        return CupertinoIcons.person_2_fill;
      case 'private':
        return CupertinoIcons.lock_fill;
      default:
        return CupertinoIcons.globe;
    }
  }

  String _visibilityLabel(String visibility, AppLocalizations loc) {
    switch (visibility) {
      case 'friends':
        return loc.visibilityFriends;
      case 'private':
        return loc.visibilityPrivate;
      default:
        return loc.visibilityPublic;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: AppSize.elevationNone,
        scrolledUnderElevation: AppSize.elevationNone,
        leading: IconButton(
          icon: Icon(
            state.isEditMode
                ? Icons.close_rounded
                : Icons.arrow_back_ios_new_rounded,
            color: AppColor.inkPrimary.of(context),
          ),
          onPressed: widget.onBack,
        ),
        title: Text(
          state.isEditMode ? loc.editChill : loc.newChill,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColor.inkPrimary.of(context),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: AppPadding.screen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Error Banner
                  if (state.errorMessage != null) ...[
                    Container(
                      padding: AppPadding.buttonCompact,
                      decoration: BoxDecoration(
                        color: AppColor.dangerSoft.of(context),
                        borderRadius: AppRadius.md,
                        border: AppBorder.all(
                          AppColor.dangerAccent
                              .of(context)
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: AppColor.dangerAccent.of(context),
                            size: AppSize.iconSm,
                          ),
                          AppGap.hSm,
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: TextStyle(
                                color: AppColor.dangerAccent.of(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppGap.vMd,
                  ],

                  // Remix Banner
                  if (state.remixParentChill != null) ...[
                    Container(
                      padding: AppPadding.buttonCompact,
                      decoration: BoxDecoration(
                        color: AppColor.primaryContainer.of(context),
                        borderRadius: AppRadius.md,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.arrow_2_circlepath,
                            color: AppColor.primary.of(context),
                            size: AppSize.iconSm,
                          ),
                          AppGap.hSm,
                          Expanded(
                            child: Text(
                              loc.chillRemixingAuthor(
                                state.remixParentChill!.author.username,
                              ),
                              style: TextStyle(
                                color: AppColor.onPrimaryContainer.of(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppGap.vMd,
                  ],

                  // Top Cover Preview + Caption Composer Card (Facebook Reels)
                  Container(
                    padding: AppPadding.cardCompact,
                    decoration: BoxDecoration(
                      color: AppColor.surfaceCard.of(context),
                      borderRadius: AppRadius.card,
                      border: AppBorder.all(
                        AppColor.outlineVariant.of(context),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCoverThumbnailCard(context, loc),
                        AppGap.hMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                key: const ValueKey('chill_caption_field'),
                                controller: widget.captionController,
                                maxLines: 5,
                                minLines: 4,
                                maxLength: 500,
                                style: TextStyle(
                                  color: AppColor.inkPrimary.of(context),
                                  fontSize: 14.5,
                                  height: 1.35,
                                ),
                                decoration: InputDecoration(
                                  hintText: loc.chillCaptionHint,
                                  hintStyle: TextStyle(
                                    color: AppColor.inkSecondary.of(context),
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: AppPadding.zero,
                                  counterStyle: TextStyle(
                                    color: AppColor.inkTertiary.of(context),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              AppGap.vXs,
                              Row(
                                children: [
                                  _QuickCaptionTokenChip(
                                    label: '#',
                                    onTap: () => _insertTokenIntoCaption('#'),
                                  ),
                                  AppGap.hSm,
                                  _QuickCaptionTokenChip(
                                    label: '@',
                                    onTap: () => _insertTokenIntoCaption('@'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  AppGap.vLg,

                  // Hashtags & Topics Card
                  Container(
                    padding: AppPadding.card,
                    decoration: BoxDecoration(
                      color: AppColor.surfaceCard.of(context),
                      borderRadius: AppRadius.card,
                      border: AppBorder.all(
                        AppColor.outlineVariant.of(context),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.chillAddTopicsTitle,
                          style: TextStyle(
                            color: AppColor.inkPrimary.of(context),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        AppGap.vSm,

                        // Inline tag input row
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const ValueKey('chill_tag_input_field'),
                                controller: _tagInputController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _commitTagInput(),
                                style: TextStyle(
                                  color: AppColor.inkPrimary.of(context),
                                  fontSize: 13.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: loc.chillAddTagHint,
                                  hintStyle: TextStyle(
                                    color: AppColor.inkSecondary.of(context),
                                    fontSize: 13,
                                  ),
                                  prefixText: '#',
                                  prefixStyle: TextStyle(
                                    color: AppColor.primary.of(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                                  filled: true,
                                  fillColor: AppColor.surfaceMuted.of(context),
                                  isDense: true,
                                  contentPadding: AppPadding.input,
                                  border: const OutlineInputBorder(
                                    borderRadius: AppRadius.input,
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            AppGap.hSm,
                            IconButton.filledTonal(
                              key: const ValueKey('chill_add_tag_button'),
                              onPressed: _commitTagInput,
                              icon: const Icon(
                                Icons.add_rounded,
                                size: AppSize.iconSm,
                              ),
                            ),
                          ],
                        ),

                        // Active selected tags
                        if (state.tags.isNotEmpty) ...[
                          AppGap.vMd,
                          Wrap(
                            spacing: AppSize.sm,
                            runSpacing: AppSize.xs,
                            children: state.tags.map((tag) {
                              return InputChip(
                                label: Text('#$tag'),
                                onDeleted: () => widget.onRemoveTag(tag),
                                backgroundColor:
                                    AppColor.primaryContainer.of(context),
                                labelStyle: TextStyle(
                                  color:
                                      AppColor.onPrimaryContainer.of(context),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                                deleteIconColor:
                                    AppColor.onPrimaryContainer.of(context),
                                side: BorderSide.none,
                              );
                            }).toList(),
                          ),
                        ],

                        AppGap.vMd,
                        Text(
                          loc.chillSuggestedTopics,
                          style: TextStyle(
                            color: AppColor.inkSecondary.of(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AppGap.vSm,
                        Wrap(
                          spacing: AppSize.sm,
                          runSpacing: AppSize.xs,
                          children: kChillSuggestedTopics.map((topic) {
                            final isSelected = state.tags.contains(topic);
                            return FilterChip(
                              label: Text('#$topic'),
                              selected: isSelected,
                              onSelected: (_) => widget.onToggleTag(topic),
                              selectedColor:
                                  AppColor.primaryContainer.of(context),
                              backgroundColor: AppColor.surfacePill.of(context),
                              checkmarkColor: AppColor.primary.of(context),
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColor.onPrimaryContainer.of(context)
                                    : AppColor.inkPrimary.of(context),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide.none,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  AppGap.vLg,

                  // Audience, Audio, Location & Interaction Controls Card
                  Material(
                    color: AppColor.surfaceCard.of(context),
                    shape: AppBorder.rounded(
                      color: AppColor.outlineVariant.of(context),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        // Audience Row
                        _PublishSettingRow(
                          icon: _visibilityIcon(state.visibility),
                          iconColor: AppColor.infoBlue.of(context),
                          title: loc.chillAudienceTitle,
                          value: _visibilityLabel(state.visibility, loc),
                          onTap: widget.onSelectAudience,
                        ),
                        Divider(
                          height: AppSize.dividerThickness,
                          indent: AppSize.dividerIndent,
                          endIndent: AppSize.dividerIndent,
                          color: AppColor.dividerSubtle.of(context),
                        ),

                        // Audio Row
                        _PublishSettingRow(
                          icon: CupertinoIcons.music_note_2,
                          iconColor: AppColor.livePink.of(context),
                          title: loc.chillAudioTool,
                          value: state.selectedAudio != null
                              ? (state.selectedAudio!.artist != null
                                  ? '${state.selectedAudio!.title} · '
                                      '${state.selectedAudio!.artist}'
                                  : state.selectedAudio!.title)
                              : loc.chillOriginalAudio,
                          onTap: widget.onSelectAudio,
                        ),
                        Divider(
                          height: AppSize.dividerThickness,
                          indent: AppSize.dividerIndent,
                          endIndent: AppSize.dividerIndent,
                          color: AppColor.dividerSubtle.of(context),
                        ),

                        // Location Row
                        _PublishSettingRow(
                          icon: Icons.location_on_outlined,
                          iconColor: AppColor.success.of(context),
                          title: loc.chillLocationTitle,
                          value: state.location,
                          trailingAction: state.location != null
                              ? IconButton(
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: AppSize.iconXs,
                                    color: AppColor.inkSecondary.of(context),
                                  ),
                                  onPressed: widget.onClearLocation,
                                )
                              : null,
                          onTap: widget.onSelectLocation,
                        ),
                        Divider(
                          height: AppSize.dividerThickness,
                          indent: AppSize.dividerIndent,
                          endIndent: AppSize.dividerIndent,
                          color: AppColor.dividerSubtle.of(context),
                        ),

                        // Allow Comments Switch
                        SwitchListTile(
                          value: state.allowComments,
                          onChanged: widget.onToggleAllowComments,
                          activeThumbColor: AppColor.primary.of(context),
                          secondary: Icon(
                            CupertinoIcons.chat_bubble_text,
                            color: AppColor.inkSecondary.of(context),
                          ),
                          title: Text(
                            loc.chillAllowComments,
                            style: TextStyle(
                              color: AppColor.inkPrimary.of(context),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            loc.chillAllowCommentsSubtitle,
                            style: TextStyle(
                              color: AppColor.inkSecondary.of(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Divider(
                          height: AppSize.dividerThickness,
                          indent: AppSize.dividerIndent,
                          endIndent: AppSize.dividerIndent,
                          color: AppColor.dividerSubtle.of(context),
                        ),

                        // Allow Remix Switch
                        SwitchListTile(
                          value: state.allowRemix,
                          onChanged: widget.onToggleAllowRemix,
                          activeThumbColor: AppColor.primary.of(context),
                          secondary: Icon(
                            CupertinoIcons.arrow_2_circlepath,
                            color: AppColor.inkSecondary.of(context),
                          ),
                          title: Text(
                            loc.chillAllowRemix,
                            style: TextStyle(
                              color: AppColor.inkPrimary.of(context),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            loc.chillAllowRemixSubtitle,
                            style: TextStyle(
                              color: AppColor.inkSecondary.of(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGap.vXxl,
                ],
              ),
            ),
          ),

          // Sticky Bottom Share Bar
          Container(
            padding: EdgeInsets.only(
              left: AppSize.lg,
              right: AppSize.lg,
              top: AppSize.md,
              bottom: MediaQuery.of(context).padding.bottom + AppSize.md,
            ),
            decoration: BoxDecoration(
              color: AppColor.surface.of(context),
              border: Border(
                top: AppBorder.hairline(AppColor.outlineVariant.of(context)),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: AppSize.buttonHeightLg,
              child: FilledButton(
                key: const ValueKey('chill_share_now_button'),
                onPressed: state.canPublish ? widget.onSubmit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColor.primary.of(context),
                  foregroundColor: AppColor.onPrimary.of(context),
                  shape: AppBorder.rounded(radius: AppSize.radiusXl),
                  elevation: AppSize.elevationNone,
                ),
                child: Text(
                  state.isEditMode ? loc.chillSaveChanges : loc.chillShareNow,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverThumbnailCard(BuildContext context, AppLocalizations loc) {
    final state = widget.state;
    final filter = resolveChillFilter(state.selectedFilterId);
    final controller = widget.videoController;

    Widget preview;
    if (state.customThumbnailPath != null &&
        state.customThumbnailPath!.isNotEmpty) {
      preview = Image.file(
        File(state.customThumbnailPath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (widget.isVideoInitialized && controller != null) {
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
    } else if (state.existingThumbnailUrl != null &&
        state.existingThumbnailUrl!.isNotEmpty) {
      final normalized = normalizeMediaUrl(
        state.existingThumbnailUrl!,
        serverHost: widget.serverHost,
      );
      preview = CachedNetworkImage(
        imageUrl: normalized,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorWidget: (_, __, ___) => Center(
          child: Icon(
            CupertinoIcons.film,
            color: AppColor.onMedia54.of(context),
            size: AppSize.iconLg,
          ),
        ),
      );
    } else {
      preview = Center(
        child: Icon(
          CupertinoIcons.film,
          color: AppColor.onMedia54.of(context),
          size: AppSize.iconLg,
        ),
      );
    }

    final durationMs = (state.effectiveDurationSeconds * 1000).round();

    return GestureDetector(
      key: const ValueKey('chill_edit_cover_card'),
      onTap: widget.onEditCover,
      child: ClipRRect(
        borderRadius: AppRadius.md,
        child: SizedBox(
          width: AppSize.storyCardWidth,
          height: 164,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: AppColor.mediaBackdrop.of(context),
                child: preview,
              ),
              if (durationMs > 0)
                Positioned(
                  top: AppSize.xs,
                  right: AppSize.xs,
                  child: Container(
                    padding: AppPadding.badge,
                    decoration: BoxDecoration(
                      color: AppColor.mediaScrim54.of(context),
                      borderRadius: AppRadius.xs,
                    ),
                    child: Text(
                      formatChillDurationMs(durationMs),
                      style: TextStyle(
                        color: AppColor.onMedia.of(context),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: AppPadding.vXs,
                  color: AppColor.mediaScrim54.of(context),
                  alignment: Alignment.center,
                  child: Text(
                    loc.chillEditCover,
                    style: TextStyle(
                      color: AppColor.onMedia.of(context),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickCaptionTokenChip extends StatelessWidget {
  const _QuickCaptionTokenChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chip,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSize.md,
          vertical: AppSize.xs,
        ),
        decoration: BoxDecoration(
          color: AppColor.surfacePill.of(context),
          borderRadius: AppRadius.chip,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColor.inkPrimary.of(context),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PublishSettingRow extends StatelessWidget {
  const _PublishSettingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
    this.value,
    this.trailingAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? value;
  final Widget? trailingAction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppPadding.listTile,
        child: Row(
          children: [
            Container(
              width: AppSize.iconButtonSm,
              height: AppSize.iconButtonSm,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: AppSize.iconSm,
              ),
            ),
            AppGap.hMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColor.inkPrimary.of(context),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (value != null && value!.isNotEmpty) ...[
                    AppGap.vXxs,
                    Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColor.inkSecondary.of(context),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingAction != null) trailingAction!,
            Icon(
              Icons.chevron_right_rounded,
              color: AppColor.inkSecondary.of(context),
              size: AppSize.iconSm,
            ),
          ],
        ),
      ),
    );
  }
}
