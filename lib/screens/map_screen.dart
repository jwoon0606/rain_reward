import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/location_service.dart';
import '../models/drain_record.dart';
import '../widgets/logo_widget.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _controller = MapController();
  Position? _currentLocation;
  List<Marker> _markers = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    Position? position = await LocationService().getCurrentLocation();
    if (position != null) {
      setState(() {
        _currentLocation = position;
      });
      _createMarkers();
    }
  }

  void _createMarkers() {
    final appState = context.read<AppState>();
    List<Marker> markers = [];

    // Add current location marker
    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
          child: const Icon(
            Icons.my_location,
            color: Colors.blue,
            size: 30,
          ),
        ),
      );
    }

    // Add drain record markers
    for (int i = 0; i < appState.drainRecords.length; i++) {
      DrainRecord record = appState.drainRecords[i];
      markers.add(
        Marker(
          point: LatLng(record.latitude, record.longitude),
          child: GestureDetector(
            onTap: () => _showMarkerInfo(record),
            child: Icon(
              Icons.location_pin,
              color: record.isCleaned ? Colors.green : Colors.red,
              size: 30,
            ),
          ),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  void _showMarkerInfo(DrainRecord record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(record.isCleaned ? '청소 완료' : '하수구 발견'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('포인트: ${record.rewardPoints}점'),
              Text('일시: ${_formatDate(record.timestamp)}'),
              Text('위도: ${record.latitude.toStringAsFixed(6)}'),
              Text('경도: ${record.longitude.toStringAsFixed(6)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrainRewardMiniLogo(size: 32),
            SizedBox(width: 12),
            Text('지도'),
          ],
        ),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _getCurrentLocation();
            },
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          // Update markers when app state changes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _createMarkers();
          });

          return _currentLocation == null
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('위치 정보를 가져오는 중...'),
                    ],
                  ),
                )
              : FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
                    initialZoom: 15.0,
                    minZoom: 5.0,
                    maxZoom: 18.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.drain_reward_app',
                    ),
                    MarkerLayer(
                      markers: _markers,
                    ),
                  ],
                );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "legend",
            onPressed: _showLegend,
            backgroundColor: Colors.white,
            child: const Icon(Icons.info, color: Colors.blue),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "center",
            onPressed: _centerOnCurrentLocation,
            backgroundColor: Colors.blue,
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showLegend() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('범례'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LegendItem(
                color: Colors.blue,
                text: '현재 위치',
              ),
              LegendItem(
                color: Colors.red,
                text: '하수구 발견 (청소 안함)',
              ),
              LegendItem(
                color: Colors.green,
                text: '하수구 청소 완료',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
  }

  void _centerOnCurrentLocation() {
    if (_currentLocation != null) {
      _controller.move(
        LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
        15.0,
      );
    }
  }
}

class LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const LegendItem({
    Key? key,
    required this.color,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(text),
        ],
      ),
    );
  }
}