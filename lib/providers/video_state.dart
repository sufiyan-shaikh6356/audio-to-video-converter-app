import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:ffmpeg_kit_flutter_new/session_state.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/background_style.dart';
import '../painters/modern_background_painter.dart';
import '../services/audio_effects_engine.dart';
import 'dart:ui' as ui;

class VideoState extends ChangeNotifier with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  XFile? _selectedAudio;
  List<String> _createdVideos = [];
  bool _isProcessing = false;
  double _progress = 0.0;
  String _progressStatus = '';
  String? _currentPlayingVideoPath;
  VideoPlayerController? _videoPlayerController;
  late AudioPlayer _audioPlayer;
  late AudioEffectsEngine _effectsEngine;
  Duration? _audioDuration;
  
  // Audio Enhancement Settings
  bool _enableNoiseReduction = false;
  bool _enableAmplifier = false;
  bool _enableEQBoost = false;
  double _audioQuality = 192.0; // kbps
  double _noiseReductionStrength = 50.0; // 0 to 100
  bool _preserveVoiceClarity = true;
  bool _isPreviewingAudio = false;
  bool _isAudioPlaying = false;
  String? _previewAudioPath;
  double _bassBoost = 0.0;
  double _trebleBoost = 0.0;
  double _amplifierGain = 1.0; // 0.0 to 2.0 dB
  bool _enableNoiseGate = true;
  double _noiseGateThreshold = -40.0; // dB
  bool _showAdvancedSettings = false;
  BackgroundStyle? _selectedStyle;
  Duration? _manualDuration;

  // Getters
  XFile? get selectedImage => _selectedImage;
  XFile? get selectedAudio => _selectedAudio;
  List<String> get createdVideos => _createdVideos;
  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  String get progressStatus => _progressStatus;
  String? get currentPlayingVideoPath => _currentPlayingVideoPath;
  VideoPlayerController? get videoPlayerController => _videoPlayerController;
  Duration? get audioDuration => _audioDuration;
  bool get enableNoiseReduction => _enableNoiseReduction;
  bool get enableAmplifier => _enableAmplifier;
  double get amplifierGain => _amplifierGain;
  bool get enableEQBoost => _enableEQBoost;
  double get audioQuality => _audioQuality;
  double get noiseReductionStrength => _noiseReductionStrength;
  bool get preserveVoiceClarity => _preserveVoiceClarity;
  bool get isPreviewingAudio => _isPreviewingAudio;
  bool get isAudioPlaying => _isAudioPlaying;
  String? get previewAudioPath => _previewAudioPath;
  double get bassBoost => _bassBoost;
  double get trebleBoost => _trebleBoost;
  bool get enableNoiseGate => _enableNoiseGate;
  double get noiseGateThreshold => _noiseGateThreshold;
  bool get showAdvancedSettings => _showAdvancedSettings;
  BackgroundStyle? get selectedStyle => _selectedStyle;
  Duration? get manualDuration => _manualDuration;
  Duration get effectiveDuration => _manualDuration ?? _audioDuration ?? const Duration(seconds: 15);
  AudioPlayer get audioPlayer => _audioPlayer;
  AudioEffectsEngine get effectsEngine => _effectsEngine;

  VideoState() {
    // Defer heavy initialization to release the UI thread and allow the splash screen to seamlessly transition
    // into the Home Screen without blocking the Flutter Engine.
    Future.delayed(const Duration(milliseconds: 100), () async {
      _initAudioPlayer();
      await _initForegroundTask();
      await _loadHistory();
      await _restoreActiveSession();
      WidgetsBinding.instance.addObserver(this);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _restoreActiveSession();
    }
  }

  Future<void> _restoreActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    final activeSessionId = prefs.getInt('active_ffmpeg_session');
    
    if (activeSessionId != null) {
      final session = await FFmpegKitConfig.getSession(activeSessionId);
      if (session != null) {
        final state = await session.getState();
        if (state == SessionState.running || state == SessionState.created) {
          _isProcessing = true;
          _progressStatus = 'Resuming encoding...';
          
          // Re-attach statistics callback
          if (session is FFmpegSession) {
            session.getStatistics().then((statsList) {
               // Let the native callback system keep ticking logic via executeAsync
            });
          }
          
          notifyListeners();
        } else {
          // It finished while we were totally dead
          await prefs.remove('active_ffmpeg_session');
          _isProcessing = false;
          notifyListeners();
          
          final returnCode = await session.getReturnCode();
          if (ReturnCode.isSuccess(returnCode)) {
             final outputPath = await _generateOutputPath(); // Might need logic mapping to real path if fully lost
             _loadHistory();
          }
        }
      }
    } else {
       // Also check FFmpegKit list directly just in case shared_prefs was wiped but process lives
       final sessions = await FFmpegKit.listSessions();
       for (var s in sessions) {
         final state = await s.getState();
         if (state == SessionState.running) {
            _isProcessing = true;
            _progressStatus = 'Resuming background job...';
           prefs.setInt('active_ffmpeg_session', s.getSessionId() ?? 0);
            notifyListeners();
            break;
         }
       }
    }
  }

  void _initAudioPlayer() {
    // Create effects engine first (owns the EQ and LoudnessEnhancer instances)
    _effectsEngine = AudioEffectsEngine();
    final pipeline = _effectsEngine.createPipeline();
    
    // Create audio player with the effects pipeline
    _audioPlayer = AudioPlayer(audioPipeline: pipeline);
    
    // Attach player reference back to the engine for session ID access
    _effectsEngine.attachPlayer(_audioPlayer);
    
    // Listen for playback state changes
    _audioPlayer.playerStateStream.listen((state) {
      final isPlaying = state.playing;
      if (_isAudioPlaying != isPlaying) {
        _isAudioPlaying = isPlaying;
        notifyListeners();
      }
      // When playback completes
      if (state.processingState == ProcessingState.completed) {
        _isAudioPlaying = false;
        _isPreviewingAudio = false;
        notifyListeners();
      }
    });
  }

  // Setters
  void setEnableNoiseReduction(bool value) {
    _enableNoiseReduction = value;
    _effectsEngine.setNoiseReduction(value);
    notifyListeners();
  }

  void setEnableAmplifier(bool value) {
    _enableAmplifier = value;
    _effectsEngine.setAmplifierEnabled(value);
    notifyListeners();
  }

  void setAmplifierGain(double value) {
    _amplifierGain = value;
    _effectsEngine.setAmplifierGain(value);
    notifyListeners();
  }

  void setEnableEQBoost(bool value) {
    _enableEQBoost = value;
    _effectsEngine.setEQEnabled(value);
    notifyListeners();
  }

  void setEnableNoiseGate(bool value) {
    _enableNoiseGate = value;
    notifyListeners();
  }

  void setNoiseGateThreshold(double value) {
    _noiseGateThreshold = value;
    notifyListeners();
  }

  void setAudioQuality(double value) {
    _audioQuality = value;
    notifyListeners();
  }

  void resetAudioEnhancements() {
    _enableNoiseReduction = false;
    _enableAmplifier = false;
    _enableEQBoost = false;
    _audioQuality = 192.0;
    _noiseReductionStrength = 50.0;
    _preserveVoiceClarity = true;
    _bassBoost = 0.0;
    _trebleBoost = 0.0;
    _amplifierGain = 1.0;
    _enableNoiseGate = true;
    _noiseGateThreshold = -40.0;

    // Update real-time engine
    _effectsEngine.setNoiseReduction(false);
    _effectsEngine.setAmplifierEnabled(false);
    _effectsEngine.setEQEnabled(false);
    _effectsEngine.setBass(0.0);
    _effectsEngine.setTreble(0.0);
    _effectsEngine.setAmplifierGain(1.0);

    notifyListeners();
    _showToast('Audio settings reset to original');
  }

  void setNoiseReductionStrength(double value) {
    _noiseReductionStrength = value;
    notifyListeners();
  }

  void setPreserveVoiceClarity(bool value) {
    _preserveVoiceClarity = value;
    notifyListeners();
  }

  void toggleAdvancedSettings() {
    _showAdvancedSettings = !_showAdvancedSettings;
    notifyListeners();
  }

  void setBassBoost(double value) {
    _bassBoost = value;
    _effectsEngine.setBass(value);
    notifyListeners();
  }

  void setTrebleBoost(double value) {
    _trebleBoost = value;
    _effectsEngine.setTreble(value);
    notifyListeners();
  }

  void setSelectedStyle(BackgroundStyle? style) {
    _selectedStyle = style;
    if (style != null) {
      _selectedImage = null;
      _clearVideoPreview();
    }
    notifyListeners();
  }

  void setCustomColor(Color color) {
    _selectedStyle = BackgroundStyle(
      id: 'custom_color',
      name: 'Custom Color',
      type: BackgroundType.color,
      color: color,
      category: 'Colors',
    );
    _selectedImage = null;
    _clearVideoPreview();
    notifyListeners();
  }

  void setManualDuration(Duration? duration) {
    _manualDuration = duration;
    notifyListeners();
  }

  void _clearVideoPreview() {
    if (_videoPlayerController != null) {
      _videoPlayerController!.dispose();
      _videoPlayerController = null;
      _currentPlayingVideoPath = null;
    }
  }

  Future<void> _initForegroundTask() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'foreground_service_channel',
        channelName: 'Video Processing Service',
        channelDescription: 'Keeps video processing active in the background',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        iconData: const NotificationIconData(
          resType: ResourceType.mipmap,
          resPrefix: ResourcePrefix.ic,
          name: 'launcher',
        ),
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: const ForegroundTaskOptions(
        interval: 5000,
        isOnceEvent: false,
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  Future<void> _startForegroundTask() async {
    if (kIsWeb) return;
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(
        notificationTitle: 'Video Processing',
        notificationText: 'Generating your video...',
      );
    } else {
      await FlutterForegroundTask.startService(
        notificationTitle: 'Video Processing',
        notificationText: 'Generating your video...',
      );
    }
  }

  Future<void> _stopForegroundTask() async {
    await FlutterForegroundTask.stopService();
  }

  void _updateProgress(double progress, String status) {
    _progress = progress;
    _progressStatus = status;
    notifyListeners();
    
    if (!kIsWeb) {
      FlutterForegroundTask.updateService(
        notificationTitle: 'Video Processing',
        notificationText: status,
      );
    }
  }

  Future<void> _loadHistory() async {
    if (kIsWeb) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final videosDir = Directory('${directory.path}/created_videos');
      if (await videosDir.exists()) {
        final files = videosDir.listSync();
        _createdVideos = files
            .where((file) => file.path.endsWith('.mp4'))
            .map((file) => file.path)
            .toList();
        notifyListeners();
      }
    } catch (e) {
      // History error
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        _selectedImage = image;
        _selectedStyle = null;
        _clearVideoPreview();
        notifyListeners();
      }
    } catch (e) {
      _showToast('Failed to pick image: $e');
    }
  }

  Future<void> pickAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        _selectedAudio = XFile(file.path);
        notifyListeners();
        await _loadAudioDuration(file.path);
      }
    } catch (e) {
      _showToast('Failed to pick audio: $e');
    }
  }

  Future<void> _loadAudioDuration(String path) async {
    try {
      await _audioPlayer.setFilePath(path);
      _audioDuration = _audioPlayer.duration;
      if (_manualDuration == null || (_audioDuration != null && _manualDuration! > _audioDuration!)) {
        _manualDuration = _audioDuration;
      }
      notifyListeners();
    } catch (e) {
      _showToast('Error loading audio: $e');
    }
  }

  Future<void> processMedia() async {
    if (_selectedImage == null && _selectedStyle == null) {
      _showToast('Please select background image or style');
      return;
    }
    if (_selectedAudio == null) {
      _showToast('Please select an audio file');
      return;
    }

    _isProcessing = true;
    _progress = 0.0;
    _progressStatus = 'Initializing...';
    notifyListeners();

    if (!kIsWeb && Platform.isAndroid) {
      await FlutterForegroundTask.requestNotificationPermission();
      // Ensure the system doesn't kill the background process during long renders
      if (!await Permission.ignoreBatteryOptimizations.isGranted) {
        await Permission.ignoreBatteryOptimizations.request();
      }
    }
    if (!kIsWeb) {
      await _startForegroundTask();
    }

    try {
      final outputPath = await _generateOutputPath();
      _updateProgress(0.05, 'Preparing files...');

      if (kIsWeb) {
        throw Exception('Video generation is currently only supported on Mobile devices.');
      }

      String imagePath = '';
      if (_selectedImage != null) {
        imagePath = _selectedImage!.path;
        final imageFile = File(imagePath);
        if (!await imageFile.exists()) throw Exception('Image file not found');
      } else if (_selectedStyle != null) {
        imagePath = await _prepareStyleBackground(_selectedStyle!);
      }

      final audioPath = _selectedAudio!.path;
      final effectiveDuration = this.effectiveDuration;

      // STAGE 1: TRY ADVANCED
      _updateProgress(0.1, 'Trying High-Quality Processing...');
      String advancedCommand = _buildEnhancedCommand(imagePath, audioPath, outputPath, effectiveDuration, mode: 'advanced');
      bool success = await _executeFFmpegWithProgress(advancedCommand, effectiveDuration, startProgress: 0.1, endProgress: 0.9);

      // STAGE 2: FALLBACK TO STANDARD
      if (!success) {
        debugPrint('Advanced filters failed, falling back to standard presets...');
        _updateProgress(0.1, 'Retrying with Standard-Quality...');
        String standardCommand = _buildEnhancedCommand(imagePath, audioPath, outputPath, effectiveDuration, mode: 'standard');
        success = await _executeFFmpegWithProgress(standardCommand, effectiveDuration, startProgress: 0.1, endProgress: 0.9);
      }

      // STAGE 3: FALLBACK TO BASIC
      if (!success) {
        debugPrint('Standard filters failed, falling back to basic processing...');
        _updateProgress(0.1, 'Final attempt: Basic Processing...');
        String basicCommand = _buildEnhancedCommand(imagePath, audioPath, outputPath, effectiveDuration, mode: 'basic');
        success = await _executeFFmpegWithProgress(basicCommand, effectiveDuration, startProgress: 0.1, endProgress: 0.9);
      }

      if (success) {
        await _finalizeVideo(outputPath);
      } else {
        throw Exception('All processing attempts failed.');
      }

    } catch (e) {
      _updateProgress(0.0, 'Error: $e');
      _showToast('Video creation failed. Check logs.');
    } finally {
      await _stopForegroundTask();
      _isProcessing = false;
      _progress = 0.0;
      _progressStatus = '';
      notifyListeners();
    }
  }

  String _getAdvancedAudioFilters() {
    List<String> af = [];
    if (_enableAmplifier) {
      af.add("dynaudnorm=p=0.9:s=5"); // Much faster than loudnorm
    }
    if (_enableNoiseReduction) {
      double strength = _noiseReductionStrength;
      double nr = 2 + (strength / 100) * 80;
      af.add("afftdn=nr=$nr:nf=-25");
      af.add("highpass=f=80");
    }
    if (_enableEQBoost) {
      af.add("equalizer=f=225:width_type=h:width=150:g=-1.5");
    }
    if (_enableNoiseGate) {
      double thr = _noiseGateThreshold;
      af.add("agate=threshold=$thr:ratio=3:attack=20:release=150");
    }
    if (_enableAmplifier) {
      af.add("acompressor=threshold=-20dB:ratio=3:1:makeup=1.2");
      af.add("volume=${_amplifierGain}dB");
    }
    if (_preserveVoiceClarity) {
      af.add("equalizer=f=1200:width_type=h:width=300:g=2,equalizer=f=3200:width_type=h:width=500:g=3");
    }
    af.add("alimiter=limit=0.95");
    return af.join(',');
  }

  String _getStandardAudioFilters() {
    List<String> af = [];
    if (_enableNoiseReduction) {
      af.add("highpass=f=100,lowpass=f=15000");
    }
    if (_enableNoiseGate) {
      double thr = _noiseGateThreshold;
      af.add("agate=threshold=$thr:ratio=2");
    }
    if (_enableAmplifier) {
      af.add("volume=${_amplifierGain}dB");
    }
    af.add("alimiter=limit=0.95");
    return af.join(',');
  }

  String _getBasicAudioFilters() {
    if (_enableAmplifier && _amplifierGain != 1.0) return "volume=${_amplifierGain}dB";
    return "";
  }

  String _buildEnhancedCommand(String imagePath, String audioPath, String outputPath, Duration duration, {String mode = 'advanced'}) {
    String audioFilters = "";
    if (mode == 'advanced') audioFilters = _getAdvancedAudioFilters();
    else if (mode == 'standard') audioFilters = _getStandardAudioFilters();
    else audioFilters = _getBasicAudioFilters();

    String vf = "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p";
    
    // Opt 1: -thread_queue_size 1024 handles long audio without locking
    // Opt 2: -framerate 1 bypasses 25fps default image ingestion
    String cmd = '-y -thread_queue_size 1024 -framerate 1 -loop 1 -t ${duration.inSeconds} -i "$imagePath" -thread_queue_size 1024 -i "$audioPath" -vf "$vf" ';
    
    if (audioFilters.isNotEmpty) {
      cmd += '-af "$audioFilters" ';
    }
    
    // Opt 3: -r 1 forces output to 1fps since there's no picture motion
    // Opt 4: -threads 0 unleashes all CPU cores
    // Opt 5: -tune stillimage entirely kills unnecessary motion estimation encoding passes
    // Opt 6: -movflags +faststart shifts the moov atom to the front, preventing ExoPlayer Source Errors
    cmd += '-shortest -max_muxing_queue_size 9999 -r 1 -threads 0 -tune stillimage -c:v libx264 -pix_fmt yuv420p -preset ultrafast -c:a aac -b:a ${_audioQuality.toInt()}k -movflags +faststart "$outputPath"';
    
    return cmd;
  }

  Future<bool> _executeFFmpegWithProgress(
    String command, 
    Duration totalDuration, 
    {double startProgress = 0.0, double endProgress = 1.0}
  ) async {
    final Completer<bool> completer = Completer<bool>();

    final prefs = await SharedPreferences.getInstance();
    
    await FFmpegKit.executeAsync(
      command,
      (session) async {
        await prefs.remove('active_ffmpeg_session');
        final code = await session.getReturnCode();
        if (!completer.isCompleted) {
          completer.complete(ReturnCode.isSuccess(code));
        }
      },
      (log) {},
      (statistics) async {
        if (!prefs.containsKey('active_ffmpeg_session')) {
           final sessions = await FFmpegKitConfig.getSessions();
           if (sessions.isNotEmpty) {
             prefs.setInt('active_ffmpeg_session', sessions.last.getSessionId() ?? 0);
           }
        }

        if (totalDuration.inMilliseconds > 0) {
          final currentMs = statistics.getTime();
          double encodeProgress = currentMs / totalDuration.inMilliseconds;
          if (encodeProgress > 1.0) encodeProgress = 1.0;
          if (encodeProgress < 0.0) encodeProgress = 0.0;
          double overallProgress = startProgress + (encodeProgress * (endProgress - startProgress));
          _updateProgress(overallProgress, 'Encoding: ${(encodeProgress * 100).toInt()}%');
        }
      },
    );

    return completer.future;
  }

  Future<void> _finalizeVideo(String outputPath) async {
    // Wait briefly to ensure the OS completely flushes the final MP4 bytes to disk
    // This prevents the ExoPlaybackException "Source error" when opening the file too fast
    await Future.delayed(const Duration(milliseconds: 500));
    
    final outputFile = File(outputPath);
    if (await outputFile.exists() && await outputFile.length() > 1000) {
      _updateProgress(1.0, 'Perfect! Video is ready.');
      if (!_createdVideos.contains(outputPath)) {
        _createdVideos.add(outputPath);
      }
      _showToast('Video created successfully!');
      await playVideo(outputPath);
    } else {
      throw Exception('Generated file is invalid.');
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

  Future<void> playVideo(String path) async {
    try {
      if (_videoPlayerController != null) {
        await _videoPlayerController!.dispose();
      }
      final videoFile = File(path);
      _currentPlayingVideoPath = path;
      _videoPlayerController = VideoPlayerController.file(videoFile);
      _videoPlayerController!.addListener(() => notifyListeners());
      await _videoPlayerController!.initialize();
      await _videoPlayerController!.setLooping(false);
      await _videoPlayerController!.play();
      notifyListeners();
    } catch (e) {
      _showToast('Error playing video: $e');
    }
  }

  Future<void> togglePlayPause() async {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      if (_videoPlayerController!.value.isPlaying) {
        await _videoPlayerController!.pause();
      } else {
        await _videoPlayerController!.play();
      }
      notifyListeners();
    }
  }

  Future<void> stopVideo() async {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      await _videoPlayerController!.pause();
      await _videoPlayerController!.seekTo(Duration.zero);
      notifyListeners();
    }
  }

  Future<void> deleteVideo(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
      _createdVideos.remove(path);
      if (_currentPlayingVideoPath == path) {
        await _videoPlayerController?.dispose();
        _videoPlayerController = null;
        _currentPlayingVideoPath = null;
      }
      notifyListeners();
      _showToast('Video deleted');
    } catch (e) {
      _showToast('Error deleting video: $e');
    }
  }

  Future<void> downloadVideo(String path) async {
    try {
      await Gal.putVideo(path);
      _showToast('Video saved to gallery!');
    } catch (e) {
      _showToast('Error saving video: $e');
    }
  }

  Future<void> shareVideo(String path) async {
    try {
      await Share.shareXFiles([XFile(path)], text: 'Created with Audio to Video Converter! 🎥');
    } catch (e) {
      _showToast('Error sharing video: $e');
    }
  }

  void removeImage() {
    _selectedImage = null;
    notifyListeners();
  }

  void removeAudio() {
    _selectedAudio = null;
    _audioDuration = null;
    notifyListeners();
  }

  Future<String> _prepareStyleBackground(BackgroundStyle style) async {
    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/bg_${style.id}_${DateTime.now().millisecondsSinceEpoch}.png';
    if (style.type == BackgroundType.asset) {
      final data = await rootBundle.load(style.assetPath!);
      await File(path).writeAsBytes(data.buffer.asUint8List());
    } else {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 1280, 720));
      if (style.type == BackgroundType.modernPainted) {
        ModernBackgroundPainter(style: style).paint(canvas, const Size(1280, 720));
      } else {
        final paint = Paint();
        if (style.type == BackgroundType.color) {
          paint.color = style.color!;
          canvas.drawRect(const Rect.fromLTWH(0, 0, 1280, 720), paint);
        } else if (style.type == BackgroundType.gradient) {
          paint.shader = ui.Gradient.linear(Offset.zero, const Offset(1280, 720), style.gradientColors!);
          canvas.drawRect(const Rect.fromLTWH(0, 0, 1280, 720), paint);
        }
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(1280, 720);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(path).writeAsBytes(byteData!.buffer.asUint8List());
    }
    return path;
  }

  void _showToast(String message) {
    Fluttertoast.showToast(msg: message);
  }

  Future<void> previewCleanedAudio() async {
    if (_selectedAudio == null) return;
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
      notifyListeners();
      return;
    }
    if (_audioPlayer.processingState == ProcessingState.ready && _audioPlayer.position > Duration.zero) {
      _isPreviewingAudio = true;
      notifyListeners();
      await _audioPlayer.play();
      return;
    }
    _isPreviewingAudio = true;
    notifyListeners();
    try {
      await _audioPlayer.setFilePath(_selectedAudio!.path);
      await _effectsEngine.reapplyAll();
      await _audioPlayer.play();
    } catch (e) {
      _showToast('Error: $e');
      _isPreviewingAudio = false;
      notifyListeners();
    }
  }

  Future<void> stopPreview() async {
    await _audioPlayer.stop();
    await _audioPlayer.seek(Duration.zero);
    _isPreviewingAudio = false;
    _isAudioPlaying = false;
    notifyListeners();
  }

  Future<void> seekAudioPreview(Duration position) async {
    await _audioPlayer.seek(position);
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _effectsEngine.release();
    _audioPlayer.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }
}
