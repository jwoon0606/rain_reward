import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../providers/app_state.dart';
import '../services/location_service.dart';
import '../models/drain_record.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isCapturing = false;
  Position? _currentLocation;
  int _currentCameraIndex = 0;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndInitialize();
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

    // Get location in parallel
    _getCurrentLocation();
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

  Future<void> _getCurrentLocation() async {
    _currentLocation = await LocationService().getCurrentLocation();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) {
      return;
    }

    if (_currentLocation == null) {
      _showSnackBar('위치 정보를 가져올 수 없습니다.');
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      // Check if location allows new record
      bool canAdd = await context.read<AppState>().canAddRecordAtLocation(
        _currentLocation!.latitude,
        _currentLocation!.longitude,
      );

      if (!canAdd) {
        _showSnackBar('이 위치는 최근 2일 내에 이미 촬영되었습니다.');
        setState(() {
          _isCapturing = false;
        });
        return;
      }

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

        int rewardPoints = context.read<AppState>().calculateRewardPoints(isCleaned);

        // Create drain record
        DrainRecord record = DrainRecord(
          latitude: _currentLocation!.latitude,
          longitude: _currentLocation!.longitude,
          imagePath: imagePath,
          timestamp: DateTime.now(),
          isCleaned: isCleaned,
          rewardPoints: rewardPoints,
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
              child: const Text('아니오 (+10포인트)'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('네 (+30포인트)'),
            ),
          ],
        );
      },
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
                CameraPreview(_controller!),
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
                if (_currentLocation == null)
                  const Positioned(
                    top: 50,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            '위치 정보를 가져오는 중...',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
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
}