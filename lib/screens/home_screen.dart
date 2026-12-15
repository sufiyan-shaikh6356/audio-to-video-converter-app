import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/media_card.dart';
import '../widgets/audio_enhancement_section.dart';
import '../widgets/video_preview_card.dart';
import '../widgets/create_video_button.dart';
import '../widgets/history_list_section.dart';
import '../widgets/style_selection_section.dart';
import '../providers/video_state.dart';
import '../theme/app_theme.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor.withAlpha(25),
              AppTheme.secondaryColor.withAlpha(12),
              AppTheme.backgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const CustomAppBar(),
              Expanded(
                child: Consumer<VideoState>(
                  builder: (context, state, child) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: MediaCard(
                                    title: 'Background',
                                    fileName: state.selectedImage?.name ?? state.selectedStyle?.name,
                                    icon: Icons.image_outlined,
                                    imagePath: state.selectedImage?.path,
                                    style: state.selectedStyle,
                                    isSelected: state.selectedImage != null || state.selectedStyle != null,
                                    onTap: () => state.pickImage(),
                                    onRemove: () {
                                      if (state.selectedImage != null) state.removeImage();
                                      if (state.selectedStyle != null) state.setSelectedStyle(null);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: MediaCard(
                                    title: 'Audio Track',
                                    fileName: state.selectedAudio?.name,
                                    icon: Icons.audiotrack_outlined,
                                    isSelected: state.selectedAudio != null,
                                    onTap: () => state.pickAudio(),
                                    onRemove: () => state.removeAudio(),
                                    extraContent: state.selectedAudio != null 
                                        ? _AudioDurationSelector(state: state)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const StyleSelectionSection(),
                          const SizedBox(height: 32),
                          // ─── Enhancement Group ───
                          _GroupSection(
                            title: 'Fine-tune Audio',
                            child: const AudioEnhancementSection(),
                          ),
                          const SizedBox(height: 32),
                          // ─── Preview & History Group ───
                          _GroupSection(
                            title: 'Review & Share',
                            backgroundColor: AppTheme.primaryColor.withAlpha(8),
                            child: Column(
                              children: [
                                const VideoPreviewCard(),
                                const SizedBox(height: 24),
                                const HistoryListSection(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CreateVideoButton(),
    );
  }
}

class _AudioDurationSelector extends StatelessWidget {
  final VideoState state;
  const _AudioDurationSelector({required this.state});

  @override
  Widget build(BuildContext context) {
    final maxDuration = state.audioDuration?.inSeconds.toDouble() ?? 60.0;
    final currentDuration = state.manualDuration?.inSeconds.toDouble() ?? (state.audioDuration?.inSeconds.toDouble() ?? 30.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Set Duration',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            Text(
              _formatDuration(Duration(seconds: currentDuration.toInt())),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: AppTheme.primaryColor.withAlpha(51),
            thumbColor: AppTheme.primaryColor,
          ),
          child: Slider(
            value: currentDuration.clamp(5.0, maxDuration),
            min: 5.0,
            max: maxDuration < 5.0 ? 5.0 : maxDuration,
            onChanged: (val) {
              if ((val - currentDuration).abs() > 1) {
                HapticFeedback.selectionClick();
                state.setManualDuration(Duration(seconds: val.toInt()));
              }
            },
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class _GroupSection extends StatelessWidget {
  final String title;
  final Widget child;
  final Color? backgroundColor;

  const _GroupSection({
    required this.title,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withAlpha(127),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1.1,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
