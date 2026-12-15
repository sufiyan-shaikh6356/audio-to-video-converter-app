import 'dart:math';
import 'package:flutter/material.dart';
import '../models/background_style.dart';

/// Renders rich, programmatic modern backgrounds for the Modern Gallery.
/// Each paint style creates a unique audio/tech-themed visual.
class ModernBackgroundPainter extends CustomPainter {
  final BackgroundStyle style;

  ModernBackgroundPainter({required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = style.gradientColors ?? [Colors.black, Colors.grey];
    
    // Draw base gradient for all styles
    _drawBaseGradient(canvas, size, colors);

    switch (style.paintStyle) {
      case 'waveform':
        _drawWaveform(canvas, size, colors);
        break;
      case 'pulse':
        _drawPulse(canvas, size, colors);
        break;
      case 'studio':
        _drawStudio(canvas, size, colors);
        break;
      case 'neon':
        _drawNeonGrid(canvas, size, colors);
        break;
      case 'ai_fusion':
        _drawAIFusion(canvas, size, colors);
        break;
      case 'minimal':
        _drawMinimal(canvas, size, colors);
        break;
      case 'spectrum':
        _drawSpectrum(canvas, size, colors);
        break;
      case 'playlist':
        _drawPlaylist(canvas, size, colors);
        break;
      case 'aurora':
        _drawAurora(canvas, size, colors);
        break;
      case 'vinyl':
        _drawVinyl(canvas, size, colors);
        break;
      case 'equalizer':
        _drawEqualizer(canvas, size, colors);
        break;
      case 'bass_drop':
        _drawBassDrop(canvas, size, colors);
        break;
      case 'frequency':
        _drawFrequency(canvas, size, colors);
        break;
      case 'headphones':
        _drawHeadphones(canvas, size, colors);
        break;
      case 'turntable':
        _drawTurntable(canvas, size, colors);
        break;
      case 'cassette':
        _drawCassette(canvas, size, colors);
        break;
      case 'soundstage':
        _drawSoundstage(canvas, size, colors);
        break;
      case 'hologram':
        _drawHologram(canvas, size, colors);
        break;
    }
  }

  void _drawBaseGradient(Canvas canvas, Size size, List<Color> colors) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors.length >= 2 ? [colors[0], colors[1]] : colors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  // ─── WAVEFORM: Audio waveform bars ───
  void _drawWaveform(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final barCount = 20;
    final barWidth = size.width / (barCount * 2);
    final rng = Random(42);

    for (int i = 0; i < barCount; i++) {
      final height = size.height * (0.15 + rng.nextDouble() * 0.55);
      final x = i * (size.width / barCount) + barWidth / 2;
      final y = (size.height - height) / 2;

      final barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            accentColor.withAlpha(180),
            accentColor.withAlpha(60),
          ],
        ).createShader(Rect.fromLTWH(x, y, barWidth, height));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, height),
          Radius.circular(barWidth / 2),
        ),
        barPaint,
      );
    }

    // Subtle glow line across center
    final glowPaint = Paint()
      ..color = accentColor.withAlpha(40)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      glowPaint,
    );
  }

  // ─── PULSE: Concentric pulse rings ───
  void _drawPulse(Canvas canvas, Size size, List<Color> colors) {
    final center = Offset(size.width / 2, size.height / 2);
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final maxRadius = size.width * 0.45;

    for (int i = 5; i >= 1; i--) {
      final radius = maxRadius * (i / 5);
      final alpha = (40 + (i * 25)).clamp(0, 255);

      final ringPaint = Paint()
        ..color = accentColor.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, ringPaint);
    }

    // Center glow dot
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(200), accentColor.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.25));
    canvas.drawCircle(center, maxRadius * 0.25, glowPaint);
  }

  // ─── STUDIO: Professional studio with EQ bars and circles ───
  void _drawStudio(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Draw circular rings (like speaker cones)
    final center = Offset(size.width * 0.7, size.height * 0.45);
    for (int i = 3; i >= 1; i--) {
      final paint = Paint()
        ..color = accentColor.withAlpha(30 + i * 20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, size.width * 0.08 * i, paint);
    }

    // EQ bars on the left
    final rng = Random(77);
    final barCount = 8;
    for (int i = 0; i < barCount; i++) {
      final barHeight = size.height * (0.1 + rng.nextDouble() * 0.4);
      final x = size.width * 0.08 + i * (size.width * 0.06);
      final y = size.height - barHeight - size.height * 0.15;

      final barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [accentColor.withAlpha(200), accentColor.withAlpha(40)],
        ).createShader(Rect.fromLTWH(x, y, size.width * 0.035, barHeight));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, size.width * 0.035, barHeight),
          const Radius.circular(2),
        ),
        barPaint,
      );
    }
  }

  // ─── NEON GRID: Synthwave / retro grid ───
  void _drawNeonGrid(Canvas canvas, Size size, List<Color> colors) {
    final neonPink = const Color(0xFFFF00FF);
    final neonCyan = const Color(0xFF00FFFF);

    // Horizontal grid lines (perspective)
    for (int i = 0; i < 8; i++) {
      final y = size.height * 0.5 + i * (size.height * 0.065);
      final alpha = (120 - i * 12).clamp(20, 255);
      final paint = Paint()
        ..color = neonPink.withAlpha(alpha)
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Vertical grid lines
    for (int i = 0; i < 10; i++) {
      final x = i * (size.width / 9);
      final paint = Paint()
        ..color = neonCyan.withAlpha(50)
        ..strokeWidth = 0.8;
      canvas.drawLine(
        Offset(x, size.height * 0.5),
        Offset(x, size.height),
        paint,
      );
    }

    // Sunset glow at horizon
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.4,
        colors: [neonPink.withAlpha(60), Colors.transparent],
      ).createShader(Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.5),
        width: size.width,
        height: size.height * 0.4,
      ));
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.3, size.width, size.height * 0.4),
      glowPaint,
    );
  }

  // ─── AI FUSION: Neural network nodes and connections ───
  void _drawAIFusion(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final rng = Random(99);
    final nodes = <Offset>[];

    // Generate node positions
    for (int i = 0; i < 12; i++) {
      nodes.add(Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      ));
    }

    // Draw connections
    final linePaint = Paint()
      ..color = accentColor.withAlpha(40)
      ..strokeWidth = 1.0;

    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final dist = (nodes[i] - nodes[j]).distance;
        if (dist < size.width * 0.5) {
          canvas.drawLine(nodes[i], nodes[j], linePaint);
        }
      }
    }

    // Draw nodes with glow
    for (final node in nodes) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [accentColor.withAlpha(150), accentColor.withAlpha(0)],
        ).createShader(Rect.fromCircle(center: node, radius: size.width * 0.04));
      canvas.drawCircle(node, size.width * 0.04, glowPaint);

      final dotPaint = Paint()..color = accentColor.withAlpha(220);
      canvas.drawCircle(node, size.width * 0.012, dotPaint);
    }
  }

  // ─── MINIMAL: Clean geometric shapes ───
  void _drawMinimal(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Large soft circle
    final circlePaint = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(60), accentColor.withAlpha(10)],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.7, size.height * 0.35),
        radius: size.width * 0.35,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.35),
      size.width * 0.35,
      circlePaint,
    );

    // Small ring
    final ringPaint = Paint()
      ..color = accentColor.withAlpha(80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(
      Offset(size.width * 0.25, size.height * 0.65),
      size.width * 0.1,
      ringPaint,
    );

    // A horizontal line accent
    final linePaint = Paint()
      ..color = accentColor.withAlpha(50)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.8),
      Offset(size.width * 0.5, size.height * 0.8),
      linePaint,
    );

    // Small dots
    final dotPaint = Paint()..color = accentColor.withAlpha(70);
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.3), 3, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.7), 3, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.45, size.height * 0.2), 2, dotPaint);
  }

  // ─── SPECTRUM: Audio spectrum analyzer bars ───
  void _drawSpectrum(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final rng = Random(33);
    final barCount = 32;
    final barWidth = size.width / (barCount * 1.3);
    final totalWidth = barCount * barWidth * 1.3;
    final startX = (size.width - totalWidth) / 2;

    for (int i = 0; i < barCount; i++) {
      // Create a bell-curve-like distribution for heights
      final normalizedPos = (i - barCount / 2).abs() / (barCount / 2);
      final baseHeight = (1.0 - normalizedPos * 0.7) * 0.6;
      final height = size.height * (baseHeight + rng.nextDouble() * 0.15);
      final x = startX + i * barWidth * 1.3;
      final y = size.height - height - size.height * 0.1;

      final gradient = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          accentColor.withAlpha(220),
          accentColor.withAlpha(100),
          accentColor.withAlpha(30),
        ],
      );

      final barPaint = Paint()
        ..shader = gradient.createShader(
          Rect.fromLTWH(x, y, barWidth, height),
        );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, height),
          Radius.circular(barWidth / 3),
        ),
        barPaint,
      );
    }
  }

  // ─── PLAYLIST: Music player / playlist theme ───
  void _drawPlaylist(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Album art placeholder circle
    final albumCenter = Offset(size.width * 0.5, size.height * 0.38);
    final albumRadius = size.width * 0.22;

    final albumGlow = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(80), accentColor.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: albumCenter, radius: albumRadius * 1.3));
    canvas.drawCircle(albumCenter, albumRadius * 1.3, albumGlow);

    final albumPaint = Paint()
      ..shader = RadialGradient(
        colors: [colors[1].withAlpha(220), colors[0].withAlpha(200)],
      ).createShader(Rect.fromCircle(center: albumCenter, radius: albumRadius));
    canvas.drawCircle(albumCenter, albumRadius, albumPaint);

    // Inner ring (vinyl hole)
    final ringPaint = Paint()
      ..color = colors[0].withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(albumCenter, albumRadius * 0.3, ringPaint);

    // Center dot
    canvas.drawCircle(albumCenter, 3, Paint()..color = accentColor.withAlpha(200));

    // Progress bar placeholder
    final progressY = size.height * 0.75;
    final bgPaint = Paint()
      ..color = Colors.white.withAlpha(20)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.15, progressY),
      Offset(size.width * 0.85, progressY),
      bgPaint,
    );

    final progressPaint = Paint()
      ..color = accentColor.withAlpha(180)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.15, progressY),
      Offset(size.width * 0.55, progressY),
      progressPaint,
    );

    // Thumb dot
    canvas.drawCircle(
      Offset(size.width * 0.55, progressY),
      4,
      Paint()..color = accentColor,
    );
  }

  // ─── AURORA: Northern lights / aurora borealis ───
  void _drawAurora(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Multiple flowing aurora bands
    for (int band = 0; band < 4; band++) {
      final path = Path();
      final yBase = size.height * (0.2 + band * 0.15);
      final amplitude = size.height * 0.08;

      path.moveTo(0, yBase);
      for (double x = 0; x <= size.width; x += 2) {
        final y = yBase +
            sin(x / size.width * pi * 2 + band * 1.5) * amplitude +
            sin(x / size.width * pi * 4 + band) * amplitude * 0.3;
        path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();

      final bandAlpha = (40 - band * 8).clamp(10, 60);
      final bandPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withAlpha(bandAlpha + 30),
            accentColor.withAlpha(bandAlpha),
            Colors.transparent,
          ],
          stops: const [0.0, 0.3, 1.0],
        ).createShader(Rect.fromLTWH(0, yBase - amplitude, size.width, size.height - yBase + amplitude));

      canvas.drawPath(path, bandPaint);
    }
  }

  // ─── VINYL: Retro vinyl record style ───
  void _drawVinyl(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxRadius = size.width * 0.4;

    // Outer disc
    final discPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          colors[1].withAlpha(200),
          colors[0].withAlpha(220),
          colors[1].withAlpha(180),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawCircle(center, maxRadius, discPaint);

    // Grooves (concentric rings)
    for (int i = 3; i <= 9; i++) {
      final groovePaint = Paint()
        ..color = Colors.black.withAlpha(25 + i * 4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(center, maxRadius * (i / 10), groovePaint);
    }

    // Label circle
    final labelPaint = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(220), accentColor.withAlpha(150)],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.25));
    canvas.drawCircle(center, maxRadius * 0.25, labelPaint);

    // Spindle hole
    canvas.drawCircle(
      center,
      maxRadius * 0.04,
      Paint()..color = colors[0],
    );

    // Reflection highlight
    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withAlpha(25), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawCircle(center, maxRadius, highlightPaint);
  }

  // ─── EQUALIZER: Classic EQ display with mirrored bars ───
  void _drawEqualizer(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final rng = Random(55);
    final barCount = 16;
    final barWidth = size.width / (barCount * 1.8);
    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final height = size.height * (0.08 + rng.nextDouble() * 0.35);
      final x = size.width * 0.1 + i * (size.width * 0.8 / barCount);

      // Top bar (mirrored upward)
      final topPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [accentColor.withAlpha(200), accentColor.withAlpha(50)],
        ).createShader(Rect.fromLTWH(x, centerY - height, barWidth, height));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, centerY - height, barWidth, height), Radius.circular(barWidth / 3)),
        topPaint,
      );

      // Bottom bar (mirrored downward)
      final botPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accentColor.withAlpha(150), accentColor.withAlpha(30)],
        ).createShader(Rect.fromLTWH(x, centerY, barWidth, height * 0.6));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, centerY, barWidth, height * 0.6), Radius.circular(barWidth / 3)),
        botPaint,
      );
    }

    // Center line
    canvas.drawLine(
      Offset(size.width * 0.05, centerY),
      Offset(size.width * 0.95, centerY),
      Paint()..color = accentColor.withAlpha(60)..strokeWidth = 0.8,
    );
  }

  // ─── BASS DROP: Expanding shockwave rings ───
  void _drawBassDrop(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final center = Offset(size.width / 2, size.height * 0.55);

    // Multiple expanding rings
    for (int i = 1; i <= 7; i++) {
      final radius = size.width * 0.05 * i;
      final alpha = (180 - i * 22).clamp(15, 255);
      final strokeWidth = (3.0 - i * 0.3).clamp(0.5, 3.0);

      final paint = Paint()
        ..color = accentColor.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
    }

    // Central glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(220), accentColor.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.08));
    canvas.drawCircle(center, size.width * 0.08, glowPaint);

    // Impact lines radiating outward
    final rng = Random(88);
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * pi * 2;
      final startR = size.width * 0.38;
      final endR = startR + size.width * (0.04 + rng.nextDouble() * 0.06);
      canvas.drawLine(
        Offset(center.dx + cos(angle) * startR, center.dy + sin(angle) * startR),
        Offset(center.dx + cos(angle) * endR, center.dy + sin(angle) * endR),
        Paint()..color = accentColor.withAlpha(50)..strokeWidth = 1.0,
      );
    }
  }

  // ─── FREQUENCY: Radio frequency sine waves ───
  void _drawFrequency(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    for (int wave = 0; wave < 5; wave++) {
      final path = Path();
      final yCenter = size.height * (0.3 + wave * 0.1);
      final amplitude = size.height * (0.06 - wave * 0.008);
      final freq = 3.0 + wave * 0.5;
      final alpha = (140 - wave * 25).clamp(20, 255);

      path.moveTo(0, yCenter);
      for (double x = 0; x <= size.width; x += 1.5) {
        final y = yCenter + sin(x / size.width * pi * freq * 2 + wave * 0.8) * amplitude;
        path.lineTo(x, y);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = accentColor.withAlpha(alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Frequency label dots
    for (int i = 0; i < 6; i++) {
      final x = size.width * (0.15 + i * 0.14);
      canvas.drawCircle(
        Offset(x, size.height * 0.82),
        2.5,
        Paint()..color = accentColor.withAlpha(60 + i * 15),
      );
    }
  }

  // ─── HEADPHONES: Headphone arc with sound waves ───
  void _drawHeadphones(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final center = Offset(size.width / 2, size.height * 0.42);
    final arcRadius = size.width * 0.28;

    // Headband arc
    final arcPaint = Paint()
      ..color = accentColor.withAlpha(160)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: arcRadius),
      pi * 1.15, pi * 0.7, false, arcPaint,
    );

    // Left ear cup
    final leftCenter = Offset(center.dx - arcRadius * 0.92, center.dy + arcRadius * 0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: leftCenter, width: size.width * 0.12, height: size.height * 0.18),
        const Radius.circular(8),
      ),
      Paint()..color = accentColor.withAlpha(120),
    );

    // Right ear cup
    final rightCenter = Offset(center.dx + arcRadius * 0.92, center.dy + arcRadius * 0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: rightCenter, width: size.width * 0.12, height: size.height * 0.18),
        const Radius.circular(8),
      ),
      Paint()..color = accentColor.withAlpha(120),
    );

    // Sound waves emanating from cups
    for (int i = 1; i <= 3; i++) {
      final waveAlpha = (80 - i * 20).clamp(10, 255);
      canvas.drawArc(
        Rect.fromCircle(center: leftCenter, radius: size.width * 0.06 * i),
        pi * 0.7, pi * 0.6, false,
        Paint()..color = accentColor.withAlpha(waveAlpha)..style = PaintingStyle.stroke..strokeWidth = 1.0,
      );
      canvas.drawArc(
        Rect.fromCircle(center: rightCenter, radius: size.width * 0.06 * i),
        -pi * 0.3, pi * 0.6, false,
        Paint()..color = accentColor.withAlpha(waveAlpha)..style = PaintingStyle.stroke..strokeWidth = 1.0,
      );
    }
  }

  // ─── TURNTABLE: DJ turntable with tonearm ───
  void _drawTurntable(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final center = Offset(size.width * 0.45, size.height * 0.5);
    final platterRadius = size.width * 0.32;

    // Platter
    canvas.drawCircle(center, platterRadius, Paint()..color = colors[1].withAlpha(150));

    // Grooves
    for (int i = 2; i <= 8; i++) {
      canvas.drawCircle(
        center, platterRadius * (i / 9),
        Paint()..color = Colors.black.withAlpha(20 + i * 3)..style = PaintingStyle.stroke..strokeWidth = 0.6,
      );
    }

    // Label
    canvas.drawCircle(center, platterRadius * 0.22,
      Paint()..color = accentColor.withAlpha(180));
    canvas.drawCircle(center, platterRadius * 0.04,
      Paint()..color = colors[0]);

    // Tonearm
    final armStart = Offset(size.width * 0.82, size.height * 0.18);
    final armMid = Offset(size.width * 0.72, size.height * 0.4);
    final armEnd = Offset(size.width * 0.58, size.height * 0.45);
    final armPaint = Paint()
      ..color = accentColor.withAlpha(140)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(armStart, armMid, armPaint);
    canvas.drawLine(armMid, armEnd, armPaint);

    // Tonearm pivot
    canvas.drawCircle(armStart, 4, Paint()..color = accentColor.withAlpha(200));
    // Stylus
    canvas.drawCircle(armEnd, 2.5, Paint()..color = accentColor);
  }

  // ─── CASSETTE: Retro cassette tape ───
  void _drawCassette(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Cassette body
    final bodyRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.7,
      height: size.height * 0.45,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(6)),
      Paint()..color = colors[1].withAlpha(60),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(6)),
      Paint()..color = accentColor.withAlpha(80)..style = PaintingStyle.stroke..strokeWidth = 1.5,
    );

    // Left reel
    final leftReel = Offset(size.width * 0.35, size.height * 0.45);
    canvas.drawCircle(leftReel, size.width * 0.08,
      Paint()..color = accentColor.withAlpha(100)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(leftReel, size.width * 0.03,
      Paint()..color = accentColor.withAlpha(150));

    // Right reel
    final rightReel = Offset(size.width * 0.65, size.height * 0.45);
    canvas.drawCircle(rightReel, size.width * 0.08,
      Paint()..color = accentColor.withAlpha(100)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(rightReel, size.width * 0.03,
      Paint()..color = accentColor.withAlpha(150));

    // Tape window
    final windowRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.58),
      width: size.width * 0.35,
      height: size.height * 0.08,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(windowRect, const Radius.circular(3)),
      Paint()..color = colors[0].withAlpha(120),
    );

    // Label area
    final labelRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.38),
      width: size.width * 0.4,
      height: size.height * 0.06,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(2)),
      Paint()..color = accentColor.withAlpha(40),
    );
  }

  // ─── SOUNDSTAGE: Concert stage with spotlights ───
  void _drawSoundstage(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;

    // Spotlights from top
    final spotPositions = [0.2, 0.4, 0.6, 0.8];
    for (final xRatio in spotPositions) {
      final spotX = size.width * xRatio;
      final path = Path()
        ..moveTo(spotX - 3, 0)
        ..lineTo(spotX + 3, 0)
        ..lineTo(spotX + size.width * 0.08, size.height * 0.85)
        ..lineTo(spotX - size.width * 0.08, size.height * 0.85)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [accentColor.withAlpha(50), accentColor.withAlpha(5)],
          ).createShader(Rect.fromLTWH(spotX - size.width * 0.1, 0, size.width * 0.2, size.height)),
      );
    }

    // Stage floor line
    canvas.drawLine(
      Offset(0, size.height * 0.85),
      Offset(size.width, size.height * 0.85),
      Paint()..color = accentColor.withAlpha(60)..strokeWidth = 1.5,
    );

    // Speaker stacks on sides
    for (final x in [size.width * 0.08, size.width * 0.88]) {
      for (int i = 0; i < 3; i++) {
        final y = size.height * 0.55 + i * size.height * 0.1;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: size.width * 0.06, height: size.height * 0.07),
            const Radius.circular(2),
          ),
          Paint()..color = accentColor.withAlpha(40 + i * 10),
        );
      }
    }
  }

  // ─── HOLOGRAM: Holographic music display ───
  void _drawHologram(Canvas canvas, Size size, List<Color> colors) {
    final accentColor = colors.length > 2 ? colors[2] : colors.last;
    final center = Offset(size.width / 2, size.height / 2);

    // Diamond shape (hologram container)
    final diamondPath = Path()
      ..moveTo(center.dx, center.dy - size.height * 0.3)
      ..lineTo(center.dx + size.width * 0.25, center.dy)
      ..lineTo(center.dx, center.dy + size.height * 0.3)
      ..lineTo(center.dx - size.width * 0.25, center.dy)
      ..close();

    canvas.drawPath(
      diamondPath,
      Paint()..color = accentColor.withAlpha(20),
    );
    canvas.drawPath(
      diamondPath,
      Paint()..color = accentColor.withAlpha(80)..style = PaintingStyle.stroke..strokeWidth = 1.5,
    );

    // Inner rotating lines (scan effect)
    for (int i = 0; i < 6; i++) {
      final y = center.dy - size.height * 0.2 + i * size.height * 0.08;
      final halfWidth = size.width * 0.15 * (1.0 - ((y - center.dy).abs() / (size.height * 0.3)));
      canvas.drawLine(
        Offset(center.dx - halfWidth, y),
        Offset(center.dx + halfWidth, y),
        Paint()..color = accentColor.withAlpha(40 + i * 8)..strokeWidth = 0.8,
      );
    }

    // Glow at center
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [accentColor.withAlpha(100), accentColor.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.12));
    canvas.drawCircle(center, size.width * 0.12, glowPaint);

    // Corner markers
    final markerSize = size.width * 0.02;
    final corners = [
      Offset(size.width * 0.12, size.height * 0.12),
      Offset(size.width * 0.88, size.height * 0.12),
      Offset(size.width * 0.12, size.height * 0.88),
      Offset(size.width * 0.88, size.height * 0.88),
    ];
    for (final corner in corners) {
      canvas.drawRect(
        Rect.fromCenter(center: corner, width: markerSize, height: markerSize),
        Paint()..color = accentColor.withAlpha(60),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ModernBackgroundPainter oldDelegate) {
    return oldDelegate.style.id != style.id;
  }
}

/// Widget wrapper for easy use in the UI
class ModernBackgroundPreview extends StatelessWidget {
  final BackgroundStyle style;
  final double? width;
  final double? height;

  const ModernBackgroundPreview({
    super.key,
    required this.style,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width ?? 80, height ?? 80),
      painter: ModernBackgroundPainter(style: style),
    );
  }
}
