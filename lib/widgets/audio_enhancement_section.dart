import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/video_state.dart';
import 'package:just_audio/just_audio.dart';

class AudioEnhancementSection extends StatelessWidget {
  const AudioEnhancementSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoState>(
      builder: (context, state, child) {
        return Column(
          children: [
            _MainToggleCard(
              title: 'Audio Enhancement',
              subtitle: 'Real-time DSP • Noise reduction & EQ',
              isEnabled: state.showAdvancedSettings,
              onToggle: (_) {
                HapticFeedback.mediumImpact();
                state.toggleAdvancedSettings();
              },
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Advanced Controls',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.heavyImpact();
                            state.resetAudioEnhancements();
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 14),
                          label: const Text('Reset to Default', style: TextStyle(fontSize: 11)),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _SettingsCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ─── Audio Quality ───
                          Row(
                            children: [
                              const Icon(Icons.high_quality_rounded, size: 18, color: AppTheme.primaryColor),
                              const SizedBox(width: 8),
                              const Text(
                                'Audio Quality',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${state.audioQuality.toInt()} kbps',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                              activeTrackColor: AppTheme.primaryColor,
                              inactiveTrackColor: AppTheme.primaryColor.withAlpha(30),
                              thumbColor: AppTheme.primaryColor,
                            ),
                            child: Slider(
                              value: state.audioQuality,
                              min: 64,
                              max: 320,
                              divisions: 4,
                              onChanged: (val) {
                                if (val != state.audioQuality) {
                                  HapticFeedback.selectionClick();
                                  state.setAudioQuality(val);
                                }
                              },
                            ),
                          ),

                          const Divider(height: 24),

                          // ─── Noise Reduction ───
                          _ToggleRow(
                            title: 'Noise Reduction',
                            icon: Icons.blur_off_rounded,
                            value: state.enableNoiseReduction,
                            onChanged: state.setEnableNoiseReduction,
                            isLive: state.isAudioPlaying,
                          ),
                          if (state.enableNoiseReduction) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.waves_rounded, size: 14, color: AppTheme.primaryColor.withAlpha(120)),
                                const SizedBox(width: 4),
                                SizedBox(
                                  width: 55,
                                  child: Text(
                                    'Strength',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 4,
                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                                      activeTrackColor: AppTheme.primaryColor,
                                      inactiveTrackColor: AppTheme.primaryColor.withAlpha(30),
                                      thumbColor: AppTheme.primaryColor,
                                    ),
                                    child: Slider(
                                      value: state.noiseReductionStrength,
                                      min: 0,
                                      max: 100,
                                      onChanged: (val) {
                                        if ((val - state.noiseReductionStrength).abs() > 1) {
                                          HapticFeedback.selectionClick();
                                          state.setNoiseReductionStrength(val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 36,
                                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withAlpha(15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${state.noiseReductionStrength.toInt()}%',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const Divider(height: 24),

                          // ─── Amplifier ───
                          _ToggleRow(
                            title: 'Amplifier',
                            icon: Icons.volume_up_rounded,
                            value: state.enableAmplifier,
                            onChanged: state.setEnableAmplifier,
                            isLive: state.isAudioPlaying,
                          ),
                          if (state.enableAmplifier) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.bolt_rounded, size: 14, color: AppTheme.primaryColor.withAlpha(120)),
                                const SizedBox(width: 4),
                                SizedBox(
                                  width: 45,
                                  child: Text(
                                    'Gain',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 4,
                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                                      activeTrackColor: AppTheme.primaryColor,
                                      inactiveTrackColor: AppTheme.primaryColor.withAlpha(30),
                                      thumbColor: AppTheme.primaryColor,
                                    ),
                                    child: Slider(
                                      value: state.amplifierGain,
                                      min: 0,
                                      max: 2.0,
                                      onChanged: (val) {
                                        if ((val - state.amplifierGain).abs() > 0.05) {
                                          HapticFeedback.selectionClick();
                                          state.setAmplifierGain(val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 42,
                                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withAlpha(15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${state.amplifierGain.toStringAsFixed(1)}dB',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16, color: Colors.transparent),
                            _ProfessionalSetting(
                              title: 'Noise Gate',
                              subtitle: 'Auto-mute background silences',
                              value: state.enableNoiseGate,
                              onChanged: state.setEnableNoiseGate,
                            ),
                            if (state.enableNoiseGate)
                                Padding(
                                  padding: const EdgeInsets.only(left: 42, top: 4),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 60,
                                        child: Text(
                                          'Threshold',
                                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                        ),
                                      ),
                                      Expanded(
                                        child: SliderTheme(
                                          data: SliderTheme.of(context).copyWith(
                                            trackHeight: 2,
                                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
                                          ),
                                          child: Slider(
                                            value: state.noiseGateThreshold,
                                            min: -60,
                                            max: -20,
                                            onChanged: (val) {
                                              if ((val - state.noiseGateThreshold).abs() > 1) {
                                                HapticFeedback.selectionClick();
                                                state.setNoiseGateThreshold(val);
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${state.noiseGateThreshold.toInt()}dB',
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                      ),
                                    ],
                                  ),
                                ),
                            const Divider(height: 12, color: Colors.transparent),
                            // Professional Limiter Notice (integrated into FFmpeg chain)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.withAlpha(15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.security_rounded, size: 14, color: Colors.blueGrey),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Smart Limiter active: Prevents clipping and distortion at high gain levels.',
                                      style: TextStyle(fontSize: 10, color: Colors.blueGrey.shade700, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const Divider(height: 24),

                          // ─── EQ Boost ───
                          _ToggleRow(
                            title: 'EQ Boost',
                            icon: Icons.graphic_eq_rounded,
                            value: state.enableEQBoost,
                            onChanged: state.setEnableEQBoost,
                            isLive: state.isAudioPlaying,
                          ),
                          if (state.enableEQBoost) ...[
                            const SizedBox(height: 8),
                            _EQSlider(
                              label: 'Bass',
                              value: state.bassBoost,
                              onChanged: state.setBassBoost,
                              icon: Icons.speaker_rounded,
                            ),
                            _EQSlider(
                              label: 'Treble',
                              value: state.trebleBoost,
                              onChanged: state.setTrebleBoost,
                              icon: Icons.surround_sound_rounded,
                            ),
                          ],

                          const SizedBox(height: 20),

                          // ─── Playback Controls ───
                          _AudioPreviewControls(state: state),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              crossFadeState: state.showAdvancedSettings
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        );
      },
    );
  }
}

// ─── AUDIO PREVIEW CONTROLS ───
class _AudioPreviewControls extends StatelessWidget {
  final VideoState state;
  const _AudioPreviewControls({required this.state});

  @override
  Widget build(BuildContext context) {
    final isPlaying = state.isAudioPlaying;
    final isPreviewing = state.isPreviewingAudio;

    return Column(
      children: [
        // Play / Pause / Stop Row
        Row(
          children: [
            Expanded(
              child: _GlowButton(
                onPressed: state.selectedAudio == null ? null : () => state.previewCleanedAudio(),
                icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                label: isPlaying ? 'Pause Preview' : (isPreviewing ? 'Resume' : 'Live Preview'),
                isPrimary: true,
              ),
            ),
            if (isPreviewing || isPlaying) ...[
              const SizedBox(width: 10),
              _GlowButton(
                onPressed: () => state.stopPreview(),
                icon: Icons.stop_rounded,
                label: 'Stop',
                isPrimary: false,
              ),
            ],
          ],
        ),

        // Live indicator & Seek bar
        if (isPreviewing || isPlaying) ...[
          const SizedBox(height: 12),
          StreamBuilder<Duration>(
            stream: state.audioPlayer.positionStream,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              final duration = state.audioPlayer.duration ?? Duration.zero;
              
              final sliderValue = position.inMilliseconds.toDouble();
              final maxSliderValue = duration.inMilliseconds.toDouble();

              return Column(
                children: [
                  // Seek Bar
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                      activeTrackColor: AppTheme.primaryColor,
                      inactiveTrackColor: AppTheme.primaryColor.withAlpha(30),
                      thumbColor: AppTheme.primaryColor,
                    ),
                    child: Slider(
                      value: sliderValue.clamp(0.0, maxSliderValue > 0 ? maxSliderValue : 1.0),
                      min: 0.0,
                      max: maxSliderValue > 0 ? maxSliderValue : 1.0,
                      onChanged: maxSliderValue > 0 
                        ? (val) {
                            state.seekAudioPreview(Duration(milliseconds: val.toInt()));
                          } 
                        : null,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(position),
                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            if (isPlaying) _LiveDot(),
                            const SizedBox(width: 4),
                            Text(
                              isPlaying ? 'LIVE EFFECTS ACTIVE' : 'PREVIEW PAUSED',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: isPlaying ? Colors.green.shade600 : Colors.blueGrey,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _formatDuration(duration),
                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],

        // Info text
        if (!isPlaying && !isPreviewing) ...[
          const SizedBox(height: 8),
          Text(
            'Adjust sliders during playback for instant effect changes',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary.withAlpha(150),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}

// ─── LIVE PULSING DOT ───
class _LiveDot extends StatefulWidget {
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.shade500.withAlpha((150 + _controller.value * 105).toInt()),
            boxShadow: [
              BoxShadow(
                color: Colors.green.shade400.withAlpha((50 + _controller.value * 80).toInt()),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── GLOW BUTTON ───
class _GlowButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool isPrimary;

  const _GlowButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isPrimary
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withAlpha(40),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            )
          : null,
      child: isPrimary
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label, style: const TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
                side: BorderSide(color: Colors.grey.withAlpha(60)),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
    );
  }
}

// ─── MAIN TOGGLE CARD ───
class _MainToggleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isEnabled;
  final Function(bool) onToggle;

  const _MainToggleCard({
    required this.title,
    required this.subtitle,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isEnabled
                  ? AppTheme.primaryColor.withAlpha(25)
                  : Colors.grey.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.tune_rounded,
              color: isEnabled ? AppTheme.primaryColor : AppTheme.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: (val) {
              HapticFeedback.mediumImpact();
              onToggle(val);
            },
            activeColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}

// ─── SETTINGS CARD ───
class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(),
      child: child,
    );
  }
}

// ─── TOGGLE ROW ───
class _ToggleRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final Function(bool) onChanged;
  final bool isLive;

  const _ToggleRow({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: value ? AppTheme.primaryColor : AppTheme.textSecondary.withAlpha(178)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: value ? Colors.black87 : AppTheme.textSecondary,
                  ),
                ),
                if (value && isLive)
                  Text(
                    'Active • real-time',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value,
              onChanged: (val) {
                HapticFeedback.lightImpact();
                onChanged(val);
              },
              activeColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── EQ SLIDER ───
class _EQSlider extends StatelessWidget {
  final String label;
  final double value;
  final Function(double) onChanged;
  final IconData icon;

  const _EQSlider({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor.withAlpha(120)),
          const SizedBox(width: 4),
          SizedBox(
            width: 45,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: AppTheme.primaryColor,
                inactiveTrackColor: AppTheme.primaryColor.withAlpha(30),
                thumbColor: AppTheme.primaryColor,
              ),
              child: Slider(
                value: value,
                min: -10,
                max: 10,
                onChanged: onChanged,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 36,
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withAlpha(15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value > 0 ? '+${value.toInt()}' : value.toInt().toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _ProfessionalSetting extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ProfessionalSetting({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.settings_input_component_rounded, size: 16, color: AppTheme.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: (val) {
            HapticFeedback.lightImpact();
            onChanged(val);
          },
          activeColor: AppTheme.primaryColor,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}
