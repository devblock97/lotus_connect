import 'package:flutter/material.dart';
import 'package:lotus_connect/app/theme/app_color.dart';
import 'package:lotus_connect/features/chill/domain/entities/chill_audio.dart';

/// Curated background audio track metadata shown in the Create Chill audio
/// picker sheet.
@immutable
class ChillAudioPreset {
  const ChillAudioPreset({
    required this.id,
    required this.title,
    required this.artist,
    required this.mood,
    required this.durationSeconds,
    required this.gradientStart,
    required this.gradientEnd,
  });

  final String id;
  final String title;
  final String artist;
  final String mood;
  final double durationSeconds;
  final AppModeColor gradientStart;
  final AppModeColor gradientEnd;

  String get durationLabel {
    final total = durationSeconds.round();
    final mins = total ~/ 60;
    final secs = (total % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  ChillAudio toChillAudio() {
    return ChillAudio(
      id: id,
      title: title,
      artist: artist,
      duration: durationSeconds,
      isOriginal: false,
    );
  }
}

const List<ChillAudioPreset> kChillAudioPresets = [
  ChillAudioPreset(
    id: 'preset_midnight_lofi',
    title: 'Midnight Lo-Fi',
    artist: 'Lotus Beats',
    mood: 'Chill',
    durationSeconds: 45,
    gradientStart: AppColor.storyMidnight1,
    gradientEnd: AppColor.storyMidnight2,
  ),
  ChillAudioPreset(
    id: 'preset_golden_hour',
    title: 'Golden Hour Drive',
    artist: 'Sunwave',
    mood: 'Warm',
    durationSeconds: 30,
    gradientStart: AppColor.storySunset2,
    gradientEnd: AppColor.storySunset3,
  ),
  ChillAudioPreset(
    id: 'preset_neon_drift',
    title: 'Neon Drift',
    artist: 'Kairo Synth',
    mood: 'Upbeat',
    durationSeconds: 60,
    gradientStart: AppColor.livePink,
    gradientEnd: AppColor.purpleAccent,
  ),
  ChillAudioPreset(
    id: 'preset_coffee_jazz',
    title: 'Rainy Coffee Jazz',
    artist: 'Acoustic Collective',
    mood: 'Cozy',
    durationSeconds: 40,
    gradientStart: AppColor.storyEmerald1,
    gradientEnd: AppColor.storyEmerald2,
  ),
  ChillAudioPreset(
    id: 'preset_ocean_breeze',
    title: 'Ocean Breeze',
    artist: 'Mizu Waves',
    mood: 'Travel',
    durationSeconds: 35,
    gradientStart: AppColor.storyOcean1,
    gradientEnd: AppColor.storyOcean2,
  ),
  ChillAudioPreset(
    id: 'preset_urban_pulse',
    title: 'Urban Pulse',
    artist: 'Metro Rhythm',
    mood: 'Energy',
    durationSeconds: 50,
    gradientStart: AppColor.storySolar1,
    gradientEnd: AppColor.storySolar2,
  ),
];

/// Suggested hashtag topics on the Create Chill Publish Details screen.
const List<String> kChillSuggestedTopics = [
  'chill',
  'vibes',
  'daily',
  'travel',
  'music',
  'funny',
  'food',
  'vlog',
];
