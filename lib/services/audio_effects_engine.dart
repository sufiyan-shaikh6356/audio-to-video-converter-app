import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Manages real-time audio effects using Android's native AudioEffect APIs.
/// 
/// Effects chain:
/// 1. NoiseSuppressor (native Android, via platform channel)
/// 2. AndroidEqualizer (via just_audio, 5-band EQ for bass/treble)
/// 3. AndroidLoudnessEnhancer (via just_audio, real-time loudness)
/// 4. AutomaticGainControl (native Android, for normalization)
class AudioEffectsEngine {
  static const _channel = MethodChannel('com.app.audio_effects');

  AudioPlayer? _audioPlayer;
  final AndroidEqualizer _equalizer = AndroidEqualizer();
  final AndroidLoudnessEnhancer _loudnessEnhancer = AndroidLoudnessEnhancer();

  // Current state
  bool _noiseReductionEnabled = false;
  bool _amplifierEnabled = false;
  bool _eqEnabled = false;
  double _bass = 0.0;   // -10 to 10
  double _treble = 0.0;  // -10 to 10
  double _amplifierGain = 1.0; // 0.0 to 2.0 dB

  AudioEffectsEngine();

  /// Returns the AudioPipeline containing our effects.
  /// Must be passed to AudioPlayer constructor.
  AudioPipeline createPipeline() {
    return AudioPipeline(
      androidAudioEffects: [
        _equalizer,
        _loudnessEnhancer,
      ],
    );
  }

  /// Attach the audio player reference after construction.
  void attachPlayer(AudioPlayer player) {
    _audioPlayer = player;
  }

  /// Get the audio session ID from the player for native effects
  Future<int?> _getAudioSessionId() async {
    try {
      return _audioPlayer?.androidAudioSessionId;
    } catch (e) {
      return null;
    }
  }

  // ─── NOISE REDUCTION ───
  
  Future<void> setNoiseReduction(bool enabled) async {
    _noiseReductionEnabled = enabled;
    final sessionId = await _getAudioSessionId();
    if (sessionId == null) return;

    try {
      if (enabled) {
        await _channel.invokeMethod('enableNoiseSuppressor', {
          'audioSessionId': sessionId,
        });
      } else {
        await _channel.invokeMethod('disableNoiseSuppressor');
      }
    } catch (e) {
      // NoiseSuppressor not available on this device
    }
  }

  Future<bool> isNoiseSuppressorAvailable() async {
    try {
      return await _channel.invokeMethod('isNoiseSuppressorAvailable') ?? false;
    } catch (e) {
      return false;
    }
  }

  // ─── EQ (Bass & Treble) ───

  Future<void> setEQEnabled(bool enabled) async {
    _eqEnabled = enabled;

    try {
      await _equalizer.setEnabled(enabled);
      if (enabled) {
        await _applyEQSettings();
      }
    } catch (e) {
      // Equalizer not available
    }
  }

  Future<void> setBass(double value) async {
    _bass = value;
    if (_eqEnabled) {
      await _applyEQSettings();
    }
  }

  Future<void> setTreble(double value) async {
    _treble = value;
    if (_eqEnabled) {
      await _applyEQSettings();
    }
  }

  Future<void> _applyEQSettings() async {
    try {
      final params = await _equalizer.parameters;
      final bands = params.bands;
      final minLevel = params.minDecibels;
      final maxLevel = params.maxDecibels;
      final range = maxLevel - minLevel;

      // Map -10..10 to the EQ's decibel range
      // Band 0 = ~60Hz (low bass)
      // Band 1 = ~230Hz (bass)
      // Band 2 = ~910Hz (midrange)
      // Band 3 = ~3600Hz (upper mid)
      // Band 4 = ~14kHz (treble)

      if (bands.length >= 5) {
        // Bass: affects bands 0 and 1
        final bassDb = ((_bass / 10.0) * (range / 2));
        await bands[0].setGain(bassDb * 1.0);  // Sub-bass
        await bands[1].setGain(bassDb * 0.8);  // Mid-bass

        // Midrange: slight attenuation when bass or treble is boosted
        final midCompensation = -((_bass.abs() + _treble.abs()) / 20.0) * (range / 4);
        await bands[2].setGain(midCompensation);

        // Treble: affects bands 3 and 4
        final trebleDb = ((_treble / 10.0) * (range / 2));
        await bands[3].setGain(trebleDb * 0.7);  // Presence
        await bands[4].setGain(trebleDb * 1.0);  // Brilliance
      }
    } catch (e) {
      // EQ parameters not available yet (no audio loaded)
    }
  }

  // ─── AMPLIFIER ───
  
  Future<void> setAmplifierEnabled(bool enabled) async {
    _amplifierEnabled = enabled;

    try {
      await _loudnessEnhancer.setEnabled(enabled);
      if (enabled) {
        await _loudnessEnhancer.setTargetGain(_amplifierGain);
        
        // AUTO-CLEANUP: If amplifier is on, force native noise suppression for a clean boost
        if (!_noiseReductionEnabled) {
          await setNoiseReduction(true);
          // Note: we don't update _noiseReductionEnabled here to keep UI state separate
        }
      } else {
        // Restore noise reduction to user's intended state when amplifier is turned off
        await setNoiseReduction(_noiseReductionEnabled);
      }
    } catch (e) {
      // Not available
    }

    // AGC helps prevent clipping
    await _setAGC(enabled);
  }

  Future<void> setAmplifierGain(double gain) async {
    _amplifierGain = gain;
    if (_amplifierEnabled) {
      try {
        await _loudnessEnhancer.setTargetGain(gain);
      } catch (e) {
        // Not available
      }
    }
  }

  Future<void> _setAGC(bool enabled) async {
    final sessionId = await _getAudioSessionId();
    if (sessionId == null) return;

    try {
      if (enabled) {
        await _channel.invokeMethod('enableAGC', {
          'audioSessionId': sessionId,
        });
      } else {
        await _channel.invokeMethod('disableAGC');
      }
    } catch (e) {
      // AGC not available
    }
  }

  // ─── APPLY ALL CURRENT SETTINGS ───

  /// Reapplies all effect settings. Call after audio source changes.
  Future<void> reapplyAll() async {
    // Small delay to ensure audio session is ready
    await Future.delayed(const Duration(milliseconds: 200));

    await setNoiseReduction(_noiseReductionEnabled);
    await setEQEnabled(_eqEnabled);
    if (_eqEnabled) {
      await _applyEQSettings();
    }
    await setAmplifierEnabled(_amplifierEnabled);
  }

  /// Releases all native effects. Call on dispose.
  Future<void> release() async {
    try {
      await _channel.invokeMethod('disableNoiseSuppressor');
      await _channel.invokeMethod('disableAGC');
    } catch (e) {
      // Ignore
    }
  }

  // ─── GETTERS ───
  bool get noiseReductionEnabled => _noiseReductionEnabled;
  bool get amplifierEnabled => _amplifierEnabled;
  double get amplifierGain => _amplifierGain;
  bool get eqEnabled => _eqEnabled;
  double get bass => _bass;
  double get treble => _treble;
}
