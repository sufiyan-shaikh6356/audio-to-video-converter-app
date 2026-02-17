import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:ffmpeg_kit_flutter_new/statistics.dart';
import 'package:ffmpeg_kit_flutter_new/log.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:animations/animations.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VideoMaker Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
          ),
        ),
      ),
      home: const MediaConverterScreen(),
    );
  }
}

class MediaConverterScreen extends StatefulWidget {
  const MediaConverterScreen({super.key});

  @override
  State<MediaConverterScreen> createState() => _MediaConverterScreenState();
}

class _MediaConverterScreenState extends State<MediaConverterScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  XFile? _selectedAudio;
  List<String> _createdVideos = [];
  bool _isProcessing = false;
  double _progress = 0.0;
  String _progressStatus = '';
  VideoPlayerController? _videoPlayerController;
  late AudioPlayer _audioPlayer;
  Duration? _audioDuration;
  
  // Audio Enhancement Settings
  bool _enableNoiseReduction = false;
  bool _enableAudioNormalization = true;
  bool _enableEQBoost = false;
  double _audioQuality = 192.0; // kbps
  double _noiseReductionLevel = 0.5;
  double _bassBoost = 0.0;
  double _trebleBoost = 0.0;
  bool _showAdvancedSettings = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _loadHistory();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = Directory('${directory.path}/created_videos').listSync();
    setState(() {
      _createdVideos = files
          .where((file) => file.path.endsWith('.mp4'))
          .map((file) => file.path)
          .toList();
    });
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      _showToast('Failed to pick image: $e');
    }
  }

  Future<void> _pickAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      
      if (result != null && result.files.single.path != null) {
        // Create XFile from the selected file
        final file = File(result.files.single.path!);
        final xFile = XFile(file.path);
        
        setState(() {
          _selectedAudio = xFile;
        });
        await _loadAudioDuration(file.path);
      }
    } catch (e) {
      _showToast('Failed to pick audio: $e');
    }
  }

  Future<void> _loadAudioDuration(String path) async {
    try {
      await _audioPlayer.setFilePath(path);
      final duration = await _audioPlayer.duration;
      setState(() {
        _audioDuration = duration;
      });
    } catch (e) {
      _showToast('Error loading audio: $e');
    }
  }

Future<void> _processMedia() async {
  if (_selectedImage == null) {
    _showToast('Please select an image');
    return;
  }
  if (_selectedAudio == null) {
    _showToast('Please select an audio file');
    return;
  }

  setState(() {
    _isProcessing = true;
    _progress = 0.0;
    _progressStatus = 'Initializing...';
  });

  try {
    final outputPath = await _generateOutputPath();
    
    setState(() {
      _progress = 0.1;
      _progressStatus = 'Preparing files...';
    });

    // Verify input files exist with proper paths
    final imageFile = File(_selectedImage!.path);
    final audioFile = File(_selectedAudio!.path);
    
    if (!await imageFile.exists()) {
      throw Exception('Image file not found: ${_selectedImage!.path}');
    }
    if (!await audioFile.exists()) {
      throw Exception('Audio file not found: ${_selectedAudio!.path}');
    }

    setState(() {
      _progress = 0.2;
      _progressStatus = 'Building command...';
    });

    // Get audio duration for proper video length
    final audioDuration = _audioDuration ?? const Duration(seconds: 30);
    
    // Escape paths properly for FFmpeg - use simple quoting
    final imagePath = _selectedImage!.path;
    final audioPath = _selectedAudio!.path;
    final outputPathEscaped = outputPath;
    
    // Use a much simpler, more compatible command
  // Force scale to 1280x720 (maintain aspect ratio, pad as needed) and 1 fps to reduce decoder strain
  final command = '-y -loop 1 -i "$imagePath" -i "$audioPath" -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p" -r 1 -c:v libx264 -profile:v baseline -level 3.0 -pix_fmt yuv420p -preset ultrafast -crf 28 -c:a aac -b:a 96k -ac 2 -ar 44100 -movflags +faststart -t ${audioDuration.inSeconds} "$outputPathEscaped"';

    print('FFmpeg command: $command');

    setState(() {
      _progress = 0.3;
      _progressStatus = 'Starting video creation...';
    });

    // Execute the command with proper error handling
    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();
    final logs = await session.getAllLogs();

    // Print logs for debugging
    for (final log in logs) {
      print('FFmpeg log: ${log.getMessage()}');
    }

    if (ReturnCode.isSuccess(returnCode)) {
      // Check if file was created successfully
      final outputFile = File(outputPath);
      if (await outputFile.exists()) {
        final fileSize = await outputFile.length();
        print('Output file size: $fileSize bytes');
        
        if (fileSize > 1000) { // At least 1KB
          setState(() {
            _progress = 1.0;
            _progressStatus = 'Video created successfully!';
            _createdVideos.add(outputPath);
          });
          _showToast('Video created successfully!');
          await _playVideo(outputPath);
        } else {
          throw Exception('Output file is too small ($fileSize bytes)');
        }
      } else {
        throw Exception('Output file was not created at $outputPath');
      }
    } else {
      // Primary method failed, try fallback
      setState(() {
        _progress = 0.5;
        _progressStatus = 'Trying alternative method...';
      });
      
      final fallbackSuccess = await _tryFallbackMethod(outputPath);
      if (fallbackSuccess) {
        setState(() {
          _progress = 1.0;
          _progressStatus = 'Video created successfully!';
          _createdVideos.add(outputPath);
        });
        _showToast('Video created successfully!');
        await _playVideo(outputPath);
      } else {
        // Try ultra-basic method
        setState(() {
          _progress = 0.7;
          _progressStatus = 'Trying basic compatibility mode...';
        });
        
        final basicSuccess = await _tryBasicMethod(outputPath);
        if (basicSuccess) {
          setState(() {
            _progress = 1.0;
            _progressStatus = 'Video created successfully!';
            _createdVideos.add(outputPath);
          });
          _showToast('Video created successfully!');
          await _playVideo(outputPath);
        } else {
          // Get error details
          String errorDetails = 'All video creation methods failed. Code: ${returnCode?.getValue()}';
          final failStackTrace = await session.getFailStackTrace();
          if (failStackTrace != null) {
            errorDetails += '\nStack: $failStackTrace';
          }
          
          // Try to extract error from logs
          if (logs.isNotEmpty) {
            // Get the last few log messages for debugging
            final lastLogs = logs.length > 5 ? logs.sublist(logs.length - 5) : logs;
            final errorMessages = lastLogs
                .map((log) => log.getMessage())
                .where((msg) => msg.toLowerCase().contains('error'))
                .toList();
            
            if (errorMessages.isNotEmpty) {
              errorDetails += '\nErrors: ${errorMessages.join(', ')}';
            }
          }
          
          throw Exception(errorDetails);
        }
      }
    }

  } catch (e) {
    print('Error in _processMedia: $e');
    setState(() {
      _progressStatus = 'Error: ${e.toString()}';
    });
    _showToast('Error creating video. Check logs for details.');
  } finally {
    // Delay to show completion before resetting
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isProcessing = false;
      _progress = 0.0;
      _progressStatus = '';
    });
  }
}


  List<String> _parseCommand(String command) {
    // Simple command parser to split arguments properly
    List<String> args = [];
    bool inQuotes = false;
    String currentArg = '';
    
    for (int i = 0; i < command.length; i++) {
      if (command[i] == '"') {
        inQuotes = !inQuotes;
      } else if (command[i] == ' ' && !inQuotes) {
        if (currentArg.isNotEmpty) {
          args.add(currentArg);
          currentArg = '';
        }
      } else {
        currentArg += command[i];
      }
    }
    
    if (currentArg.isNotEmpty) {
      args.add(currentArg);
    }
    
    return args;
  }
// Add this method to help debug file issues
Future<void> _debugFileInfo() async {
  print('Image path: ${_selectedImage?.path}');
  print('Audio path: ${_selectedAudio?.path}');
  
  if (_selectedImage != null) {
    final imageFile = File(_selectedImage!.path);
    print('Image exists: ${await imageFile.exists()}');
    if (await imageFile.exists()) {
      print('Image size: ${await imageFile.length()} bytes');
    }
  }
  
  if (_selectedAudio != null) {
    final audioFile = File(_selectedAudio!.path);
    print('Audio exists: ${await audioFile.exists()}');
    if (await audioFile.exists()) {
      print('Audio size: ${await audioFile.length()} bytes');
    }
  }
}



  Future<bool> _tryFallbackMethod(String outputPath) async {
    try {
      // Get audio duration for proper video length
      final audioDuration = _audioDuration ?? const Duration(seconds: 30);
      
      // Ultra-compatible fallback command
      final imagePath = _selectedImage!.path;
      final audioPath = _selectedAudio!.path;
      
  final fallbackCommand = '-y -loop 1 -i "$imagePath" -i "$audioPath" -vf "scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2,format=yuv420p" -r 1 -c:v libx264 -profile:v baseline -level 3.0 -pix_fmt yuv420p -preset ultrafast -crf 30 -c:a aac -b:a 96k -ac 2 -ar 44100 -movflags +faststart -t ${audioDuration.inSeconds} "$outputPath"';

      print('Fallback command: $fallbackCommand');
      
      final session = await FFmpegKit.execute(fallbackCommand);
      final returnCode = await session.getReturnCode();
      
      if (ReturnCode.isSuccess(returnCode) && await File(outputPath).exists()) {
        final fileSize = await File(outputPath).length();
        print('Fallback output file size: $fileSize bytes');
        return fileSize > 1000; // File should be larger than 1KB
      }
      
      return false;
    } catch (e) {
      print('Fallback method failed: $e');
      return false;
    }
  }

  Future<bool> _tryBasicMethod(String outputPath) async {
    try {
      // Get audio duration for proper video length
      final audioDuration = _audioDuration ?? const Duration(seconds: 30);
      
      // Most basic command possible with maximum compatibility
      final imagePath = _selectedImage!.path;
      final audioPath = _selectedAudio!.path;
      
  final basicCommand = '-y -loop 1 -i "$imagePath" -i "$audioPath" -vf "scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2,format=yuv420p" -r 1 -c:v libx264 -profile:v baseline -level 3.0 -pix_fmt yuv420p -preset ultrafast -crf 32 -c:a aac -b:a 64k -ac 1 -ar 32000 -shortest "$outputPath"';

      print('Basic command: $basicCommand');
      
      final session = await FFmpegKit.execute(basicCommand);
      final returnCode = await session.getReturnCode();
      
      if (ReturnCode.isSuccess(returnCode) && await File(outputPath).exists()) {
        final fileSize = await File(outputPath).length();
        print('Basic output file size: $fileSize bytes');
        return fileSize > 1000; // File should be larger than 1KB
      }
      
      return false;
    } catch (e) {
      print('Basic method failed: $e');
      return false;
    }
  }

  Future<String> _generateOutputPath() async {
    final directory = await getApplicationDocumentsDirectory();
    final videosDir = Directory('${directory.path}/created_videos');
    if (!await videosDir.exists()) {
      await videosDir.create(recursive: true);
    }
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${videosDir.path}/output_$timestamp.mp4';
  }

String _buildFFmpegCommand(String outputPath) {
  // Get audio duration for proper video length
  final audioDuration = _audioDuration ?? const Duration(seconds: 30);
  
  // Simple, reliable command with maximum compatibility
  final imagePath = _selectedImage!.path;
  final audioPath = _selectedAudio!.path;
  
  final command = '-y -loop 1 -i "$imagePath" -i "$audioPath" -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p" -r 1 -c:v libx264 -profile:v baseline -level 3.0 -pix_fmt yuv420p -preset ultrafast -crf 28 -c:a aac -b:a 96k -ac 2 -ar 44100 -movflags +faststart -t ${audioDuration.inSeconds} "$outputPath"';

  return command;
}
Future<void> _playVideo(String path) async {
  try {
    // Dispose of previous controller if exists
    if (_videoPlayerController != null) {
      await _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }

    // Verify file exists
    final videoFile = File(path);
    if (!await videoFile.exists()) {
      throw Exception('Video file not found at: $path');
    }

    final fileSize = await videoFile.length();
    print('Video file size: $fileSize bytes');
    
    if (fileSize < 1000) {
      throw Exception('Video file is too small ($fileSize bytes), likely corrupt');
    }

    print('Initializing video player for: $path');
    
    // Create new controller
    _videoPlayerController = VideoPlayerController.file(videoFile);
    
    // Add listener to update UI when video state changes
    _videoPlayerController!.addListener(() {
      if (mounted) {
        setState(() {});
        // Check for errors
        if (_videoPlayerController!.value.hasError) {
          print('Video player error: ${_videoPlayerController!.value.errorDescription}');
          _showToast('Video playback error: ${_videoPlayerController!.value.errorDescription}');
        }
      }
    });
    
    // Initialize the controller with error handling and timeout
    try {
      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Video initialization timeout - file may be corrupted');
        },
      );
      
      print('Video player initialized successfully');
      print('Video duration: ${_videoPlayerController!.value.duration}');
      print('Video size: ${_videoPlayerController!.value.size}');
      
      // Set to loop the video
      await _videoPlayerController!.setLooping(true);
      
      // Start playing
      await _videoPlayerController!.play();
      
      // Update UI
      if (mounted) {
        setState(() {});
      }
    } catch (initError) {
      print('Error initializing video player: $initError');
      // Dispose the controller if initialization failed
      if (_videoPlayerController != null) {
        await _videoPlayerController!.dispose();
        _videoPlayerController = null;
      }
      
      // Show user-friendly error message
      if (initError.toString().contains('EXCEEDS_CAPABILITIES') || 
          initError.toString().contains('FORMAT_UNSUPPORTED')) {
        throw Exception('Video format not supported on this device. Try recreating the video.');
      } else if (initError.toString().contains('timeout')) {
        throw Exception('Video file appears to be corrupted. Please recreate the video.');
      } else {
        throw Exception('Failed to play video: ${initError.toString()}');
      }
    }
    
  } catch (e) {
    print('Error in _playVideo: $e');
    _showToast('Error playing video: $e');
    // Ensure controller is disposed on error
    if (_videoPlayerController != null) {
      await _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }
    if (mounted) {
      setState(() {});
    }
  }
}

  Future<void> _downloadVideo(String path) async {
    try {
      // Request permissions
      await Permission.storage.request();
      await Permission.photos.request();
      
      // Save video to gallery
      await Gal.putVideo(path);
      _showToast('Video saved to gallery!');
    } catch (e) {
      _showToast('Error saving video: $e');
    }
  }

  Future<void> _shareVideo(String path) async {
    try {
      final videoFile = File(path);
      if (!await videoFile.exists()) {
        _showToast('Video file not found');
        return;
      }

      final xFile = XFile(path);
      await Share.shareXFiles(
        [xFile],
        text: 'Check out this awesome video I created with VideoMaker Pro! 🎥✨',
        subject: 'My Video Creation',
      );
    } catch (e) {
      _showToast('Error sharing video: $e');
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primary.withOpacity(0.1),
              colorScheme.secondary.withOpacity(0.05),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colorScheme.primary, colorScheme.secondary],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.video_camera_back,
                        color: colorScheme.onPrimary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VideoMaker Pro',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            'Create stunning videos from images and audio',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                HistoryScreen(videos: _createdVideos),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: animation.drive(
                                  Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                                ),
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.history,
                        color: colorScheme.primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Media Selection Cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildMediaCard(
                              context,
                              icon: Icons.image_outlined,
                              title: 'Background Image',
                              subtitle: _selectedImage == null 
                                  ? 'Tap to select' 
                                  : _selectedImage!.name,
                              isSelected: _selectedImage != null,
                              onTap: _pickImage,
                              gradient: [
                                colorScheme.primary.withOpacity(0.1),
                                colorScheme.primary.withOpacity(0.05),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildMediaCard(
                              context,
                              icon: Icons.music_note_outlined,
                              title: 'Audio Track',
                              subtitle: _selectedAudio == null 
                                  ? 'Tap to select' 
                                  : _selectedAudio!.name,
                              isSelected: _selectedAudio != null,
                              onTap: _pickAudio,
                              gradient: [
                                colorScheme.secondary.withOpacity(0.1),
                                colorScheme.secondary.withOpacity(0.05),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Audio Duration Display
                      if (_audioDuration != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceVariant.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Audio Duration: ${_formatDuration(_audioDuration!)}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Audio Enhancement Settings
                      _buildAudioEnhancementSection(context, colorScheme),
                      
                      const SizedBox(height: 32),
                      
                      // Create Video Button
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _canCreateVideo()
                                ? [colorScheme.primary, colorScheme.secondary]
                                : [Colors.grey.shade400, Colors.grey.shade500],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _canCreateVideo() ? [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ] : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _canCreateVideo() && !_isProcessing ? _processMedia : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  // Button Content
                                  SizedBox(
                                    height: 20,
                                    child: _isProcessing
                                        ? Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    colorScheme.onPrimary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Creating Magic...',
                                                style: TextStyle(
                                                  color: colorScheme.onPrimary,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.video_call,
                                                color: colorScheme.onPrimary,
                                                size: 24,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Create Video',
                                                style: TextStyle(
                                                  color: colorScheme.onPrimary,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                  
                                  // Progress Bar and Status
                                  if (_isProcessing) ...[
                                    const SizedBox(height: 16),
                                    Column(
                                      children: [
                                        // Progress Bar
                                        Container(
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: colorScheme.onPrimary.withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: LinearProgressIndicator(
                                            value: _progress,
                                            backgroundColor: Colors.transparent,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              colorScheme.onPrimary,
                                            ),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        // Progress Status Text
                                        Text(
                                          _progressStatus,
                                          style: TextStyle(
                                            color: colorScheme.onPrimary.withOpacity(0.9),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Processing Progress Card (shown when processing)
                      if (_isProcessing)
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: colorScheme.primary.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.video_settings,
                                      color: colorScheme.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Processing Video',
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                        Text(
                                          _progressStatus,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurface.withOpacity(0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${(_progress * 100).toInt()}%',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Detailed Progress Bar
                              Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceVariant.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: LinearProgressIndicator(
                                  value: _progress,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.primary,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Progress Steps
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildProgressStep(
                                    'Initialize',
                                    _progress >= 0.1,
                                    colorScheme,
                                  ),
                                  _buildProgressStep(
                                    'Process',
                                    _progress >= 0.5,
                                    colorScheme,
                                  ),
                                  _buildProgressStep(
                                    'Finalize',
                                    _progress >= 0.9,
                                    colorScheme,
                                  ),
                                  _buildProgressStep(
                                    'Complete',
                                    _progress >= 1.0,
                                    colorScheme,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      
                      // Video Preview
                      Container(
  height: 300,
  decoration: BoxDecoration(
    color: colorScheme.surfaceVariant.withOpacity(0.3),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: colorScheme.outline.withOpacity(0.2),
    ),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: _videoPlayerController != null && 
            _videoPlayerController!.value.isInitialized
        ? Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: _videoPlayerController!.value.aspectRatio,
                  child: VideoPlayer(_videoPlayerController!),
                ),
              ),
              // Download button
              Positioned(
                bottom: 16,
                right: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      onPressed: _createdVideos.isNotEmpty 
                          ? () => _shareVideo(_createdVideos.last)
                          : null,
                      backgroundColor: colorScheme.secondary,
                      heroTag: "share_btn",
                      child: Icon(
                        Icons.share_rounded,
                        color: colorScheme.onSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton.small(
                      onPressed: _createdVideos.isNotEmpty 
                          ? () => _downloadVideo(_createdVideos.last)
                          : null,
                      backgroundColor: colorScheme.primary,
                      heroTag: "download_btn",
                      child: Icon(
                        Icons.download_rounded,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // Play/pause button overlay
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    if (_videoPlayerController != null && 
                        _videoPlayerController!.value.isInitialized) {
                      if (_videoPlayerController!.value.isPlaying) {
                        _videoPlayerController!.pause();
                      } else {
                        _videoPlayerController!.play();
                      }
                    }
                  },
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: !_videoPlayerController!.value.isPlaying ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _videoPlayerController!.value.isPlaying 
                              ? Icons.pause 
                              : Icons.play_arrow,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isProcessing)
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.primary,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_circle_outline,
                      size: 60,
                      color: colorScheme.primary.withOpacity(0.6),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  _isProcessing ? 'Processing video...' : 'Video preview will appear here',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
  ),
),
                      
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    required List<Color> gradient,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected 
                ? gradient
                : [
                    colorScheme.surfaceVariant.withOpacity(0.3),
                    colorScheme.surfaceVariant.withOpacity(0.1),
                  ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? gradient.first.withOpacity(0.3)
                : colorScheme.outline.withOpacity(0.2),
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: gradient.first.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ] : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected 
                    ? Colors.white.withOpacity(0.2)
                    : colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: isSelected 
                    ? colorScheme.primary
                    : colorScheme.primary.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressStep(String label, bool isCompleted, ColorScheme colorScheme) {
    return Column(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isCompleted 
                ? colorScheme.primary 
                : colorScheme.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(
              color: isCompleted 
                  ? colorScheme.primary 
                  : colorScheme.outline.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: isCompleted
              ? Icon(
                  Icons.check,
                  color: colorScheme.onPrimary,
                  size: 12,
                )
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isCompleted 
                ? colorScheme.primary 
                : colorScheme.onSurface.withOpacity(0.6),
            fontSize: 10,
            fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  bool _canCreateVideo() {
    return _selectedImage != null && _selectedAudio != null;
  }

  Widget _buildAudioEnhancementSection(BuildContext context, ColorScheme colorScheme) {
    return Column(
      children: [
        // Audio Enhancement Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primary.withOpacity(0.1),
                colorScheme.secondary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.tune,
                      color: colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Audio Enhancement',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Improve your audio quality',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _showAdvancedSettings,
                    onChanged: (value) {
                      setState(() {
                        _showAdvancedSettings = value;
                      });
                    },
                    activeColor: colorScheme.primary,
                  ),
                ],
              ),
              
              if (_showAdvancedSettings) ...[
                const SizedBox(height: 20),
                
                // Audio Quality Setting
                _buildSliderSetting(
                  context,
                  'Audio Quality (kbps)',
                  _audioQuality,
                  96.0,
                  320.0,
                  (value) => setState(() => _audioQuality = value),
                  Icons.high_quality,
                  colorScheme,
                ),
                
                const SizedBox(height: 16),
                
                // Quick Settings Row
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickToggle(
                        context,
                        'Noise Reduction',
                        _enableNoiseReduction,
                        (value) => setState(() => _enableNoiseReduction = value),
                        Icons.noise_control_off,
                        colorScheme,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickToggle(
                        context,
                        'Audio Normalization',
                        _enableAudioNormalization,
                        (value) => setState(() => _enableAudioNormalization = value),
                        Icons.volume_up,
                        colorScheme,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(width: 12),
                
                _buildQuickToggle(
                  context,
                  'EQ Enhancement',
                  _enableEQBoost,
                  (value) => setState(() => _enableEQBoost = value),
                  Icons.equalizer,
                  colorScheme,
                ),
                
                if (_enableNoiseReduction) ...[
                  const SizedBox(height: 16),
                  _buildSliderSetting(
                    context,
                    'Noise Reduction Level',
                    _noiseReductionLevel,
                    0.0,
                    1.0,
                    (value) => setState(() => _noiseReductionLevel = value),
                    Icons.noise_control_off,
                    colorScheme,
                  ),
                ],
                
                if (_enableEQBoost) ...[
                  const SizedBox(height: 16),
                  _buildSliderSetting(
                    context,
                    'Bass Boost (dB)',
                    _bassBoost,
                    -10.0,
                    10.0,
                    (value) => setState(() => _bassBoost = value),
                    Icons.speaker,
                    colorScheme,
                  ),
                  const SizedBox(height: 16),
                  _buildSliderSetting(
                    context,
                    'Treble Boost (dB)',
                    _trebleBoost,
                    -10.0,
                    10.0,
                    (value) => setState(() => _trebleBoost = value),
                    Icons.speaker_group,
                    colorScheme,
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSliderSetting(
    BuildContext context,
    String title,
    double value,
    double min,
    double max,
    Function(double) onChanged,
    IconData icon,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  value.toStringAsFixed(title.contains('kbps') ? 0 : 1),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colorScheme.primary,
              inactiveTrackColor: colorScheme.primary.withOpacity(0.3),
              thumbColor: colorScheme.primary,
              overlayColor: colorScheme.primary.withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickToggle(
    BuildContext context,
    String title,
    bool value,
    Function(bool) onChanged,
    IconData icon,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: value 
            ? colorScheme.primary.withOpacity(0.1) 
            : colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value 
              ? colorScheme.primary.withOpacity(0.3)
              : colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: value ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.6),
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: value ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: colorScheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class HistoryScreen extends StatelessWidget {
  final List<String> videos;

  const HistoryScreen({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primary.withOpacity(0.1),
              colorScheme.secondary.withOpacity(0.05),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Creations',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${videos.length} videos created',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: videos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.video_library_outlined,
                                size: 80,
                                color: colorScheme.primary.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No videos yet',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create your first video to see it here',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: videos.length,
                        itemBuilder: (context, index) {
                          final videoPath = videos[index];
                          final fileName = videoPath.split('/').last;
                          final date = DateTime.fromMillisecondsSinceEpoch(
                            int.tryParse(fileName.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0
                          );
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colorScheme.outline.withOpacity(0.2),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.shadow.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation, secondaryAnimation) =>
                                          VideoDetailScreen(videoPath),
                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                        return FadeTransition(opacity: animation, child: child);
                                      },
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              colorScheme.primary,
                                              colorScheme.secondary,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Icon(
                                          Icons.play_arrow,
                                          color: colorScheme.onPrimary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Video ${index + 1}',
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: colorScheme.onSurface,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatDate(date),
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: colorScheme.onSurface.withOpacity(0.6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: colorScheme.primary,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class VideoDetailScreen extends StatefulWidget {
  final String videoPath;

  const VideoDetailScreen(this.videoPath, {super.key});

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      final videoFile = File(widget.videoPath);
      if (!await videoFile.exists()) {
        throw Exception('Video file not found');
      }

      _controller = VideoPlayerController.file(videoFile);
      
      // Add listener for state changes
      _controller.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller.value.isPlaying;
          });
        }
      });

      await _controller.initialize();
      await _controller.setLooping(true);
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error initializing video player: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveToGallery() async {
    try {
      await Permission.storage.request();
      await Permission.photos.request();
      await Gal.putVideo(widget.videoPath);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Video saved to gallery!'),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _shareVideo() async {
    try {
      final videoFile = File(widget.videoPath);
      if (!await videoFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Video file not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final xFile = XFile(widget.videoPath);
      await Share.shareXFiles(
        [xFile],
        text: 'Check out this awesome video I created with VideoMaker Pro! 🎥✨',
        subject: 'My Video Creation',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing video: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fileName = widget.videoPath.split('/').last;
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black.withOpacity(0.8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Video Player',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          fileName,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _shareVideo,
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.share_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _saveToGallery,
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.download_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Video Player
            Expanded(
              child: Center(
                child: _isLoading
                    ? Container(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: colorScheme.primary,
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Loading video...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _controller.value.isInitialized
                        ? GestureDetector(
                            onTap: () {
                              setState(() {
                                _isPlaying = !_isPlaying;
                                _isPlaying ? _controller.play() : _controller.pause();
                              });
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AspectRatio(
                                  aspectRatio: _controller.value.aspectRatio,
                                  child: VideoPlayer(_controller),
                                ),
                                if (!_isPlaying)
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 60,
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : const Text(
                            'Error loading video',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
              ),
            ),
            
            // Controls
            if (!_isLoading && _controller.value.isInitialized)
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.black.withOpacity(0.8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () {
                        _controller.seekTo(Duration.zero);
                        setState(() {
                          _isPlaying = false;
                        });
                        _controller.pause();
                      },
                      icon: const Icon(
                        Icons.replay,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colorScheme.primary, colorScheme.secondary],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPlaying = !_isPlaying;
                            _isPlaying ? _controller.play() : _controller.pause();
                          });
                        },
                        icon: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final position = _controller.value.position;
                        final duration = _controller.value.duration;
                        final newPosition = position + const Duration(seconds: 10);
                        _controller.seekTo(
                          newPosition > duration ? duration : newPosition,
                        );
                      },
                      icon: const Icon(
                        Icons.forward_10,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}