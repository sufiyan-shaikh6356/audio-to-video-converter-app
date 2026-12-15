import 'package:flutter/material.dart';

enum BackgroundType { asset, color, gradient, modernPainted }

class BackgroundStyle {
  final String id;
  final String name;
  final BackgroundType type;
  final String? assetPath;
  final Color? color;
  final List<Color>? gradientColors;
  final String category;
  final String? paintStyle;

  BackgroundStyle({
    required this.id,
    required this.name,
    required this.type,
    this.assetPath,
    this.color,
    this.gradientColors,
    required this.category,
    this.paintStyle,
  });

  static List<BackgroundStyle> getModernGallery() {
    return [
      // Audio Waveform - deep blue with cyan accents
      BackgroundStyle(
        id: 'modern_1',
        name: 'Waveform',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0A0E27), const Color(0xFF1A2980), const Color(0xFF26D0CE)],
        category: 'Modern',
        paintStyle: 'waveform',
      ),
      // Pulse - dark with neon pink/magenta audio pulse
      BackgroundStyle(
        id: 'modern_2',
        name: 'Pulse',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0D0D0D), const Color(0xFF6B0F1A), const Color(0xFFFF006E)],
        category: 'Modern',
        paintStyle: 'pulse',
      ),
      // Studio - professional dark studio with warm tones
      BackgroundStyle(
        id: 'modern_3',
        name: 'Studio',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFFE94560)],
        category: 'Modern',
        paintStyle: 'studio',
      ),
      // Neon Grid - synthwave neon grid
      BackgroundStyle(
        id: 'modern_4',
        name: 'Neon',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0F0C29), const Color(0xFF302B63), const Color(0xFF24243E)],
        category: 'Modern',
        paintStyle: 'neon',
      ),
      // AI Fusion - tech/AI neural network
      BackgroundStyle(
        id: 'modern_5',
        name: 'AI Fusion',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF000428), const Color(0xFF004E92), const Color(0xFF00D2FF)],
        category: 'Modern',
        paintStyle: 'ai_fusion',
      ),
      // Minimal - clean abstract
      BackgroundStyle(
        id: 'modern_6',
        name: 'Minimal',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFFF8F9FA), const Color(0xFFE8EAF6), const Color(0xFFC5CAE9)],
        category: 'Modern',
        paintStyle: 'minimal',
      ),
      // Spectrum - audio spectrum analyzer
      BackgroundStyle(
        id: 'modern_7',
        name: 'Spectrum',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0B0B0B), const Color(0xFF1B5E20), const Color(0xFF00E676)],
        category: 'Modern',
        paintStyle: 'spectrum',
      ),
      // Playlist - music player / playlist style
      BackgroundStyle(
        id: 'modern_8',
        name: 'Playlist',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF1D1135), const Color(0xFF7B1FA2), const Color(0xFFE040FB)],
        category: 'Modern',
        paintStyle: 'playlist',
      ),
      // Aurora - aurora borealis motion
      BackgroundStyle(
        id: 'modern_9',
        name: 'Aurora',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0D1B2A), const Color(0xFF1B4332), const Color(0xFF2DD4BF)],
        category: 'Modern',
        paintStyle: 'aurora',
      ),
      // Vinyl - vinyl record / retro music
      BackgroundStyle(
        id: 'modern_10',
        name: 'Vinyl',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF2C2C2C), const Color(0xFF3E3E3E), const Color(0xFFFF8C00)],
        category: 'Modern',
        paintStyle: 'vinyl',
      ),
      // ─── 8 NEW MODERN STYLES ───
      // Equalizer - classic EQ display
      BackgroundStyle(
        id: 'modern_11',
        name: 'Equalizer',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)],
        category: 'Modern',
        paintStyle: 'equalizer',
      ),
      // Bass Drop - deep bass vibration
      BackgroundStyle(
        id: 'modern_12',
        name: 'Bass Drop',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF1A0A2E), const Color(0xFF3D1C6C), const Color(0xFFBE3AFA)],
        category: 'Modern',
        paintStyle: 'bass_drop',
      ),
      // Frequency - radio frequency waves
      BackgroundStyle(
        id: 'modern_13',
        name: 'Frequency',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0C0C1D), const Color(0xFF1E3A5F), const Color(0xFF48CAE4)],
        category: 'Modern',
        paintStyle: 'frequency',
      ),
      // Headphones - headphone silhouette style
      BackgroundStyle(
        id: 'modern_14',
        name: 'Headphones',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF141E30), const Color(0xFF243B55), const Color(0xFF64FFDA)],
        category: 'Modern',
        paintStyle: 'headphones',
      ),
      // Turntable - DJ turntable style
      BackgroundStyle(
        id: 'modern_15',
        name: 'Turntable',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF1A1A1A), const Color(0xFF333333), const Color(0xFFFF4081)],
        category: 'Modern',
        paintStyle: 'turntable',
      ),
      // Cassette - retro cassette tape
      BackgroundStyle(
        id: 'modern_16',
        name: 'Cassette',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF2D1B69), const Color(0xFF43356B), const Color(0xFFFFB347)],
        category: 'Modern',
        paintStyle: 'cassette',
      ),
      // Soundstage - concert/soundstage lights
      BackgroundStyle(
        id: 'modern_17',
        name: 'Soundstage',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0A0A0A), const Color(0xFF1B1B3A), const Color(0xFFFF6B6B)],
        category: 'Modern',
        paintStyle: 'soundstage',
      ),
      // Hologram - holographic music display
      BackgroundStyle(
        id: 'modern_18',
        name: 'Hologram',
        type: BackgroundType.modernPainted,
        gradientColors: [const Color(0xFF0D0D2B), const Color(0xFF1A1A4E), const Color(0xFF00FFE7)],
        category: 'Modern',
        paintStyle: 'hologram',
      ),
    ];
  }

  static List<BackgroundStyle> getSolidColors() {
    return [
      BackgroundStyle(id: 'color_1', name: 'Deep Royal', type: BackgroundType.color, color: const Color(0xFF1A237E), category: 'Colors'),
      BackgroundStyle(id: 'color_2', name: 'Sage Green', type: BackgroundType.color, color: const Color(0xFF43A047), category: 'Colors'),
      BackgroundStyle(id: 'color_3', name: 'Warm Orange', type: BackgroundType.color, color: const Color(0xFFE65100), category: 'Colors'),
      BackgroundStyle(id: 'color_4', name: 'Soft Pink', type: BackgroundType.color, color: const Color(0xFFF06292), category: 'Colors'),
      BackgroundStyle(id: 'color_5', name: 'Slate Gray', type: BackgroundType.color, color: const Color(0xFF455A64), category: 'Colors'),
      BackgroundStyle(id: 'color_6', name: 'Pure White', type: BackgroundType.color, color: const Color(0xFFFFFFFF), category: 'Colors'),
      BackgroundStyle(id: 'color_7', name: 'Deep Black', type: BackgroundType.color, color: const Color(0xFF121212), category: 'Colors'),
      BackgroundStyle(id: 'color_8', name: 'Vibrant Red', type: BackgroundType.color, color: const Color(0xFFD32F2F), category: 'Colors'),
    ];
  }
}
