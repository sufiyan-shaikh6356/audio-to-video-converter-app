import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_theme.dart';
import '../providers/video_state.dart';
import 'package:flutter/services.dart';

class HistoryListSection extends StatelessWidget {
  const HistoryListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoState>(
      builder: (context, state, child) {
        final videos = state.createdVideos.reversed.toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title removed (provided by _GroupSection)
            if (videos.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                decoration: const BoxDecoration(),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.movie_creation_outlined,
                        size: 40,
                        color: AppTheme.primaryColor.withAlpha(127),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your masterpieces will appear here',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Let's create your first video!",
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final path = videos[index];
                  return _VideoHistoryItem(path: path);
                },
              ),
          ],
        );
      },
    );
  }
}

class _VideoHistoryItem extends StatefulWidget {
  final String path;
  const _VideoHistoryItem({required this.path});

  @override
  State<_VideoHistoryItem> createState() => _VideoHistoryItemState();
}

class _VideoHistoryItemState extends State<_VideoHistoryItem> {
  String? _thumbnailPath;
  late File _file;
  String _date = '';
  String _size = '';

  @override
  void initState() {
    super.initState();
    _file = File(widget.path);
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    if (await _file.exists()) {
      final stat = await _file.stat();
      final sizeMb = (await _file.length()) / (1024 * 1024);
      
      if (mounted) {
        setState(() {
          _date = DateFormat('MMM dd, yyyy • HH:mm').format(stat.modified);
          _size = '${sizeMb.toStringAsFixed(1)} MB';
        });
      }
      
      final thumb = await VideoThumbnail.thumbnailFile(
        video: widget.path,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 128,
        quality: 50,
      );
      
      if (mounted) {
        setState(() {
          _thumbnailPath = thumb;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<VideoState>(context, listen: false);
    final isSelected = state.videoPlayerController?.dataSource == widget.path;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryColor.withAlpha(12) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor.withAlpha(51) : Colors.grey.withAlpha(25),
        ),
        boxShadow: isSelected ? [] : [AppTheme.softShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            state.playVideo(widget.path);
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 100,
                    height: 60,
                    color: Colors.black.withAlpha(25),
                    child: _thumbnailPath != null
                        ? Image.file(File(_thumbnailPath!), fit: BoxFit.cover)
                        : const Center(child: Icon(Icons.movie_outlined, size: 24, color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.path.split('/').last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_date • $_size',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onSelected: (value) {
                    if (value == 'share') {
                      state.shareVideo(widget.path);
                    } else if (value == 'delete') {
                      _showDeleteDialog(context, state);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'share',
                      child: Row(
                        children: [
                          Icon(Icons.share_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Share'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, VideoState state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Video?'),
        content: const Text('This will permanently remove the video from your storage.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              state.deleteVideo(widget.path);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
