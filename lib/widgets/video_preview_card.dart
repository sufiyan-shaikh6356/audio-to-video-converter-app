import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../providers/video_state.dart';
import '../models/background_style.dart';
import '../painters/modern_background_painter.dart';
import 'dart:io';

class VideoPreviewCard extends StatelessWidget {
  const VideoPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoState>(
      builder: (context, state, child) {
        final controller = state.videoPlayerController;
        final hasVideo = controller != null && controller.value.isInitialized;
        final currentPath = state.currentPlayingVideoPath;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title removed (provided by _GroupSection)
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withAlpha(25), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(51),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (hasVideo)
                      Center(
                        child: AspectRatio(
                          aspectRatio: controller.value.aspectRatio,
                          child: VideoPlayer(controller),
                        ),
                      )
                    else
                      _buildPlaceholder(state),
                    
                    if (hasVideo) ...[
                      // Gradient Overlay for controls
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            state.togglePlayPause();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withAlpha(153),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Play/Pause Center Button
                      if (!controller.value.isPlaying)
                        IgnorePointer(
                          child: Icon(
                            Icons.play_arrow_rounded,
                            size: 80,
                            color: Colors.white.withAlpha(178),
                          ),
                        ),

                      // Bottom Playback Controls
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (details) {
                                final box = context.findRenderObject() as RenderBox;
                                final localPosition = box.globalToLocal(details.globalPosition);
                                final relative = localPosition.dx / box.size.width;
                                final duration = controller.value.duration;
                                if (duration > Duration.zero) {
                                  controller.seekTo(duration * relative);
                                }
                              },
                              child: VideoProgressIndicator(
                                controller,
                                allowScrubbing: true,
                                colors: VideoProgressColors(
                                  playedColor: AppTheme.primaryColor,
                                  bufferedColor: Colors.white.withAlpha(76),
                                  backgroundColor: Colors.white.withAlpha(25),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              color: Colors.black.withAlpha(102),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      state.togglePlayPause();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.stop_rounded, color: Colors.white, size: 20),
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      state.stopVideo();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_formatDuration(controller.value.position)} / ${_formatDuration(controller.value.duration)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (hasVideo && currentPath != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        state.downloadVideo(currentPath);
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('DOWNLOAD'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: AppTheme.primaryColor.withAlpha(51)),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        state.shareVideo(currentPath);
                      },
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('SHARE'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: AppTheme.primaryColor.withAlpha(102),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPlaceholder(VideoState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.play_circle_outline_rounded,
          size: 64,
          color: Colors.white.withAlpha(51),
        ),
        const SizedBox(height: 12),
        Text(
          'Your video will appear here',
          style: TextStyle(color: Colors.white.withAlpha(127)),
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
