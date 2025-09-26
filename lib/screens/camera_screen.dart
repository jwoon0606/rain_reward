import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:math' as math;
import '../providers/app_state.dart';
import '../models/drain_record.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with TickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isCapturing = false;
  int _currentCameraIndex = 0;

  // Character animation controllers
  late AnimationController _characterAnimController;
  late Animation<double> _characterBounceAnimation;
  late AnimationController _characterSwayController;
  late Animation<double> _characterSwayAnimation;
  int _currentCharacterIndex = 0;
  List<String> _availableCharacters = [];
  double _characterScale = 1.0;
  Offset _characterPosition = const Offset(0.5, 0.7); // Normalized position

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndInitialize();
    _initializeCharacterAnimations();
    _loadAvailableCharacters();
  }

  void _initializeCharacterAnimations() {
    // Bounce animation
    _characterAnimController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _characterBounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _characterAnimController,
        curve: Curves.elasticInOut,
      ),
    );

    // Sway animation
    _characterSwayController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _characterSwayAnimation = Tween<double>(
      begin: -0.05,
      end: 0.05,
    ).animate(
      CurvedAnimation(
        parent: _characterSwayController,
        curve: Curves.easeInOut,
      ),
    );

    // Start animations
    _characterAnimController.repeat(reverse: true);
    _characterSwayController.repeat(reverse: true);
  }

  Future<void> _loadAvailableCharacters() async {
    // Load actual character images from assets/images/
    setState(() {
      _availableCharacters = [
        'KakaoTalk_Photo_2025-09-26-08-21-17 001.png',
        'KakaoTalk_Photo_2025-09-26-08-21-19 002.png',
        'KakaoTalk_Photo_2025-09-26-08-21-19 003.png',
      ];
    });
  }

  Future<void> _checkPermissionsAndInitialize() async {
    // Check camera permission
    var cameraStatus = await Permission.camera.status;
    if (!cameraStatus.isGranted) {
      cameraStatus = await Permission.camera.request();
    }

    if (cameraStatus.isGranted) {
      await _initializeCamera();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('카메라 권한이 필요합니다')),
        );
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      print('Starting camera initialization...');
      _cameras = await availableCameras();
      print('Available cameras: ${_cameras?.length ?? 0}');

      if (_cameras != null && _cameras!.isNotEmpty) {
        // Find front camera (usually lens direction is front)
        int frontCameraIndex = 0;
        for (int i = 0; i < _cameras!.length; i++) {
          print('Camera ${i}: ${_cameras![i].name}, Direction: ${_cameras![i].lensDirection}');
          if (_cameras![i].lensDirection == CameraLensDirection.front) {
            frontCameraIndex = i;
          }
        }

        // Use front camera by default
        _currentCameraIndex = frontCameraIndex;
        final selectedCamera = _cameras![_currentCameraIndex];
        print('Using camera: ${selectedCamera.name}, Direction: ${selectedCamera.lensDirection}');

        _controller = CameraController(
          selectedCamera,
          ResolutionPreset.high,  // Use high resolution for better quality
          enableAudio: false,     // Disable audio recording
        );

        await _controller!.initialize();
        print('Camera initialized successfully');

        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
        }
      } else {
        print('No cameras available');
      }
    } catch (e) {
      print('Error initializing camera: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('카메라 초기화 실패: $e')),
        );
      }
    }
  }


  @override
  void dispose() {
    _controller?.dispose();
    _characterAnimController.dispose();
    _characterSwayController.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) {
      return;
    }


    setState(() {
      _isCapturing = true;
    });

    try {

      final image = await _controller!.takePicture();

      // Show confirmation dialog
      bool? result = await _showConfirmationDialog(image.path);

      if (result == true) {
        // Save the image permanently
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = path.join(directory.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');
        await File(image.path).copy(imagePath);

        // Show cleaning confirmation dialog
        bool isCleaned = await _showCleaningDialog() ?? false;

        // Show risk level dialog
        RiskLevel? riskLevel = await _showRiskLevelDialog();
        if (riskLevel == null) {
          setState(() {
            _isCapturing = false;
          });
          return;
        }

        int rewardPoints = context.read<AppState>().calculateRewardPointsWithRisk(isCleaned, riskLevel);

        // Create drain record without location
        DrainRecord record = DrainRecord(
          latitude: 0.0,
          longitude: 0.0,
          imagePath: imagePath,
          timestamp: DateTime.now(),
          isCleaned: isCleaned,
          rewardPoints: rewardPoints,
          riskLevel: riskLevel,
        );

        bool success = await context.read<AppState>().addDrainRecord(record);

        if (success) {
          _showSnackBar('기록이 저장되었습니다! +${rewardPoints}포인트');
          Navigator.of(context).pop();
        } else {
          _showSnackBar('기록 저장에 실패했습니다.');
        }
      }
    } catch (e) {
      print('Error taking picture: $e');
      _showSnackBar('사진 촬영에 실패했습니다.');
    }

    setState(() {
      _isCapturing = false;
    });
  }

  Future<bool?> _showConfirmationDialog(String imagePath) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('사진 확인'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.file(File(imagePath)),
              const SizedBox(height: 16),
              const Text('이 사진을 저장하시겠습니까?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('다시 찍기'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('저장'),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showCleaningDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('청소 완료'),
          content: const Text('하수구를 청소하셨나요?\n청소 시 추가 보너스 포인트가 지급됩니다!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('아니오'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('네'),
            ),
          ],
        );
      },
    );
  }

  Future<RiskLevel?> _showRiskLevelDialog() async {
    return showDialog<RiskLevel>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('⚠️ 위험도 선택'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('하수구의 위험도를 선택해주세요.'),
              const SizedBox(height: 16),
              _buildRiskOption(RiskLevel.low, '🟢 낮음', '안전한 위치 (+5포인트)', Colors.green),
              const SizedBox(height: 8),
              _buildRiskOption(RiskLevel.medium, '🟡 보통', '일반적인 위치 (+10포인트)', Colors.orange),
              const SizedBox(height: 8),
              _buildRiskOption(RiskLevel.high, '🔴 높음', '위험한 위치 (+20포인트)', Colors.red),
              const SizedBox(height: 8),
              _buildRiskOption(RiskLevel.extreme, '⚠️ 매우 높음', '매우 위험한 위치 (+30포인트)', Colors.purple),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRiskOption(RiskLevel level, String label, String description, Color color) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(level),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _switchCamera() async {
    if (_cameras == null || _cameras!.length <= 1) return;

    setState(() {
      _isInitialized = false;
    });

    // Switch to next camera
    _currentCameraIndex = (_currentCameraIndex + 1) % _cameras!.length;

    // Dispose old controller
    await _controller?.dispose();

    // Initialize new camera
    _controller = CameraController(
      _cameras![_currentCameraIndex],
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      print('Switched to camera: ${_cameras![_currentCameraIndex].name}');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Error switching camera: $e');
      _showSnackBar('카메라 전환 실패');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('하수구 촬영'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isInitialized && _controller != null && _controller!.value.isInitialized
          ? Stack(
              children: [
                // Camera preview
                CameraPreview(_controller!),

                // Character overlay - 캐릭터 오버레이
                _buildCharacterOverlay(),

                // Camera controls on top
                Positioned(
                  bottom: 50,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingActionButton(
                      onPressed: _isCapturing ? null : _takePicture,
                      backgroundColor: Colors.white,
                      child: _isCapturing
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.camera, color: Colors.blue, size: 30),
                    ),
                  ),
                ),

                // Camera switch button (if multiple cameras available)
                if (_cameras != null && _cameras!.length > 1)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: FloatingActionButton.small(
                      onPressed: _switchCamera,
                      backgroundColor: Colors.black54,
                      child: const Icon(Icons.cameraswitch, color: Colors.white),
                    ),
                  ),

                // Character control hints
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          '🎭 캐릭터 조작',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '• 드래그: 이동',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        Text(
                          '• 탭: 캐릭터 변경',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        Text(
                          '• 더블탭: 포즈 변경',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('카메라를 초기화하는 중...'),
                ],
              ),
            ),
    );
  }

  Widget _buildCharacterOverlay() {
    // Use actual character images if available
    if (_availableCharacters.isNotEmpty) {
      return _buildImageCharacter();
    }
    // Fallback to emoji if no images
    return _buildEmojiCharacter();
  }

  Widget _buildImageCharacter() {
    return Positioned(
      left: MediaQuery.of(context).size.width * _characterPosition.dx - 75,
      top: MediaQuery.of(context).size.height * _characterPosition.dy - 75,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _characterPosition = Offset(
              (_characterPosition.dx + details.delta.dx / MediaQuery.of(context).size.width)
                  .clamp(0.1, 0.9),
              (_characterPosition.dy + details.delta.dy / MediaQuery.of(context).size.height)
                  .clamp(0.3, 0.8),
            );
          });
        },
        onTap: _switchCharacter,
        onDoubleTap: _randomPose,
        child: AnimatedBuilder(
          animation: Listenable.merge([_characterBounceAnimation, _characterSwayAnimation]),
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translate(0.0, _characterBounceAnimation.value * 20 - 10)
                ..rotateZ(_characterSwayAnimation.value)
                ..scale(_characterScale),
              child: Container(
                width: 150,
                height: 150,
                child: Image.asset(
                  'assets/images/${_availableCharacters[_currentCharacterIndex % _availableCharacters.length]}',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    print('Error loading image: $error');
                    // Fallback to emoji if image fails
                    return Center(
                      child: Text(
                        '🐸',
                        style: const TextStyle(fontSize: 80),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmojiCharacter() {
    final emojis = ['🐸', '🦆', '🐢', '🐙', '🦀', '🐠', '🐳', '🦈', '🐊', '🦩'];
    final currentEmoji = emojis[_currentCharacterIndex % emojis.length];

    return Positioned(
      left: MediaQuery.of(context).size.width * _characterPosition.dx - 50,
      top: MediaQuery.of(context).size.height * _characterPosition.dy - 50,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _characterPosition = Offset(
              (_characterPosition.dx + details.delta.dx / MediaQuery.of(context).size.width)
                  .clamp(0.1, 0.9),
              (_characterPosition.dy + details.delta.dy / MediaQuery.of(context).size.height)
                  .clamp(0.3, 0.8),
            );
          });
        },
        onTap: _switchCharacter,
        onDoubleTap: _randomPose,
        child: AnimatedBuilder(
          animation: Listenable.merge([_characterBounceAnimation, _characterSwayAnimation]),
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translate(0.0, _characterBounceAnimation.value * 15 - 7.5)
                ..rotateZ(_characterSwayAnimation.value)
                ..scale(_characterScale),
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    currentEmoji,
                    style: const TextStyle(fontSize: 60),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }


  void _switchCharacter() {
    setState(() {
      if (_availableCharacters.isEmpty) {
        // Switch between emoji characters
        _currentCharacterIndex = (_currentCharacterIndex + 1) % 10;
      } else {
        _currentCharacterIndex = (_currentCharacterIndex + 1) % _availableCharacters.length;
      }
      _randomPose();
    });
  }

  void _randomPose() {
    final random = math.Random();

    setState(() {
      // Random scale for different poses
      _characterScale = 0.8 + random.nextDouble() * 0.6; // 0.8 to 1.4

      // Random bounce speed
      _characterAnimController.duration = Duration(
        milliseconds: 1500 + random.nextInt(2000),
      );
      _characterAnimController.forward(from: 0);

      // Random sway
      _characterSwayController.duration = Duration(
        milliseconds: 2000 + random.nextInt(2000),
      );
      _characterSwayController.forward(from: 0);
    });

    // Show pose change feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('귀여운 포즈! 🎉'),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.purple.withOpacity(0.8),
      ),
    );
  }
}