import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../models/background_style.dart';
import '../painters/modern_background_painter.dart';

class MediaCard extends StatelessWidget {
  final String title;
  final String? fileName;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final String? imagePath;
  final bool isSelected;
  final Widget? extraContent;
  final BackgroundStyle? style;

  const MediaCard({
    super.key,
    required this.title,
    this.fileName,
    required this.icon,
    required this.onTap,
    this.onRemove,
    this.imagePath,
    this.isSelected = false,
    this.extraContent,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: isSelected ? 1.02 : 1.0,
      child: Container(
        constraints: const BoxConstraints(minHeight: 180),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? AppTheme.primaryColor.withAlpha(25)
                  : Colors.black.withAlpha(12),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor.withAlpha(127) : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // ─── Image/Style Background ───
              if (imagePath != null)
                Positioned.fill(
                  child: Image.file(
                    File(imagePath!),
                    fit: BoxFit.cover,
                  ),
                )
              else if (style != null)
                Positioned.fill(
                  child: _buildStyleBackground(),
                ),

              // ─── Overlay for readability ───
              if (imagePath != null || style != null)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(20),
                          Colors.black.withAlpha(180),
                        ],
                      ),
                    ),
                  ),
                ),

              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTap();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? (imagePath != null || style != null ? Colors.white.withAlpha(204) : AppTheme.primaryColor)
                                : (imagePath != null || style != null ? Colors.white.withAlpha(51) : AppTheme.primaryColor.withAlpha(25)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Stack(
                            children: [
                              Icon(
                                icon,
                                color: isSelected 
                                    ? (imagePath != null || style != null ? Colors.black87 : Colors.white)
                                    : (imagePath != null || style != null ? Colors.white : AppTheme.primaryColor),
                                size: 22,
                              ),
                              if (isSelected)
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check, size: 8, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: (imagePath != null || style != null) ? Colors.white : AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (fileName != null || style != null)
                          Flexible(
                            child: Text(
                              fileName ?? style?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: (imagePath != null || style != null) 
                                    ? Colors.white.withAlpha(204) 
                                    : AppTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        if (extraContent != null) ...[
                          const SizedBox(height: 8),
                          extraContent!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (isSelected && onRemove != null)
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    padding: const EdgeInsets.all(12), // Increase hit area
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(51),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.close, size: 14, color: Colors.red),
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      onRemove?.call();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStyleBackground() {
    if (style == null) return const SizedBox();

    switch (style!.type) {
      case BackgroundType.asset:
        return Image.asset(style!.assetPath!, fit: BoxFit.cover);
      case BackgroundType.color:
        return Container(color: style!.color);
      case BackgroundType.gradient:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: style!.gradientColors!,
            ),
          ),
        );
      case BackgroundType.modernPainted:
        return CustomPaint(
          painter: ModernBackgroundPainter(style: style!),
          size: Size.infinite,
        );
    }
  }
}
