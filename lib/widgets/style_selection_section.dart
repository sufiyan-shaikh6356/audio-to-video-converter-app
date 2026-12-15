import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/video_state.dart';
import '../models/background_style.dart';
import '../painters/modern_background_painter.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class StyleSelectionSection extends StatefulWidget {
  const StyleSelectionSection({super.key});

  @override
  State<StyleSelectionSection> createState() => _StyleSelectionSectionState();
}

class _StyleSelectionSectionState extends State<StyleSelectionSection> {
  bool _isExpanded = false;
  String _selectedCategory = 'Modern Gallery';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Collapsed Tile Header
        GestureDetector(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: _isExpanded
                  ? AppTheme.primaryColor.withAlpha(15)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isExpanded
                    ? AppTheme.primaryColor.withAlpha(51)
                    : Colors.grey.withAlpha(30),
              ),
              boxShadow: [AppTheme.softShadow],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.palette_rounded,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Background Style',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Consumer<VideoState>(
                        builder: (context, state, _) {
                          final styleName = state.selectedStyle?.name;
                          return Text(
                            styleName != null
                                ? 'Selected: $styleName'
                                : 'Tap to choose a style',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _isExpanded
                        ? AppTheme.primaryColor
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Animated Expand Section
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          sizeCurve: Curves.easeInOut,
          crossFadeState: _isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: _buildExpandedContent(),
        ),
      ],
    );
  }

  Widget _buildExpandedContent() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(178),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withAlpha(20)),
        ),
        child: Column(
          children: [
            // Category Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCategoryChip('Modern', Icons.auto_awesome_rounded),
                const SizedBox(width: 8),
                _buildCategoryChip('Colors', Icons.color_lens_rounded),
              ],
            ),

            const SizedBox(height: 14),

            // Compact Horizontal Style List
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _buildCategoryContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon) {
    final categoryKey = label == 'Modern' ? 'Modern Gallery' : label;
    final isSelected = _selectedCategory == categoryKey;

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = categoryKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withAlpha(25)
              : Colors.grey.withAlpha(15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor.withAlpha(76)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryContent() {
    switch (_selectedCategory) {
      case 'Colors':
        return _HorizontalStyleList(
          key: const ValueKey('colors'),
          styles: BackgroundStyle.getSolidColors(),
          showCustomColorButton: true,
        );
      case 'Modern Gallery':
        return _HorizontalStyleList(
          key: const ValueKey('modern'),
          styles: BackgroundStyle.getModernGallery(),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _HorizontalStyleList extends StatelessWidget {
  final List<BackgroundStyle> styles;
  final bool showCustomColorButton;

  const _HorizontalStyleList({
    super.key,
    required this.styles,
    this.showCustomColorButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: styles.length + (showCustomColorButton ? 1 : 0),
        itemBuilder: (context, index) {
          if (showCustomColorButton && index == styles.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: _CustomColorButton(),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(right: 10, top: 2, bottom: 2),
            child: _StyleItemCard(style: styles[index]),
          );
        },
      ),
    );
  }
}

class _CustomColorButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<VideoState>(
      builder: (context, state, child) {
        final isCustom = state.selectedStyle?.id == 'custom_color';
        final customColor = isCustom ? state.selectedStyle!.color! : Colors.grey;

        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: GestureDetector(
            onTap: () => _showColorPicker(context, state),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isCustom ? customColor : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCustom
                      ? AppTheme.primaryColor
                      : Colors.grey.withAlpha(51),
                  width: isCustom ? 2.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                  if (isCustom)
                    BoxShadow(
                      color: AppTheme.primaryColor.withAlpha(76),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    color: isCustom
                        ? (customColor.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white)
                        : AppTheme.textSecondary,
                    size: 26,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Custom',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: isCustom
                          ? (customColor.computeLuminance() > 0.5
                              ? Colors.black54
                              : Colors.white70)
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showColorPicker(BuildContext context, VideoState state) {
    Color pickerColor = state.selectedStyle?.id == 'custom_color'
        ? state.selectedStyle!.color!
        : AppTheme.primaryColor;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Pick a Background Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) => pickerColor = color,
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.setCustomColor(pickerColor);
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }
}

class _StyleItemCard extends StatelessWidget {
  final BackgroundStyle style;

  const _StyleItemCard({required this.style});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoState>(
      builder: (context, state, child) {
        final isSelected = state.selectedStyle?.id == style.id;

        return GestureDetector(
          onTap: () => state.setSelectedStyle(isSelected ? null : style),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 200),
            scale: isSelected ? 1.05 : 1.0,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.primaryColor.withAlpha(76),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : [AppTheme.softShadow],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Positioned.fill(child: _buildStylePreview()),
                    if (isSelected)
                      Positioned(
                        top: 5,
                        right: 5,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 10, color: Colors.white),
                        ),
                      ),
                    // Style name label at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(127),
                            ],
                          ),
                        ),
                        child: Text(
                          style.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStylePreview() {
    switch (style.type) {
      case BackgroundType.asset:
        if (style.assetPath != null) {
          return Image.asset(
            style.assetPath!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey.withAlpha(25),
              child: const Center(
                child: Icon(Icons.broken_image_rounded, color: Colors.grey, size: 20),
              ),
            ),
          );
        }
        return Container(color: Colors.grey.withAlpha(25));
      case BackgroundType.color:
        return Container(color: style.color);
      case BackgroundType.gradient:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: style.gradientColors!,
            ),
          ),
        );
      case BackgroundType.modernPainted:
        return ModernBackgroundPreview(style: style);
    }
  }
}
