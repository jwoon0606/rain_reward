import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../providers/app_state.dart';
import '../models/drain_record.dart';
import '../widgets/logo_widget.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrainRewardMiniLogo(size: 32),
            SizedBox(width: 12),
            Text('촬영 기록'),
          ],
        ),
        backgroundColor: Colors.blue,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (appState.drainRecords.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_camera_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    '아직 촬영 기록이 없습니다.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '하수구를 발견하면 촬영해보세요!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort records by timestamp (most recent first)
          List<DrainRecord> sortedRecords = List.from(appState.drainRecords);
          sortedRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: sortedRecords.length,
            itemBuilder: (context, index) {
              DrainRecord record = sortedRecords[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(record.imagePath),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                  title: Text(
                    record.isCleaned ? '청소 완료' : '하수구 발견',
                    style: TextStyle(
                      color: record.isCleaned ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDateTime(record.timestamp),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '위험도: ${_getRiskLevelText(record.riskLevel)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '+${record.rewardPoints}P',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onTap: () => _showRecordDetail(context, record),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}년 ${dateTime.month}월 ${dateTime.day}일 '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showRecordDetail(BuildContext context, DrainRecord record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(record.isCleaned ? '청소 완료' : '하수구 발견'),
                backgroundColor: record.isCleaned ? Colors.green : Colors.orange,
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.file(
                        File(record.imagePath),
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 64,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow('촬영 일시', _formatDateTime(record.timestamp)),
                    _buildDetailRow('위도', record.latitude.toStringAsFixed(6)),
                    _buildDetailRow('경도', record.longitude.toStringAsFixed(6)),
                    _buildDetailRow('청소 여부', record.isCleaned ? '완료' : '미완료'),
                    _buildDetailRow('위험도', _getRiskLevelText(record.riskLevel)),
                    _buildDetailRow('획득 포인트', '${record.rewardPoints}점'),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _getRiskLevelBadge(RiskLevel riskLevel) {
    Color color;
    String emoji;

    switch (riskLevel) {
      case RiskLevel.low:
        color = Colors.green;
        emoji = '🟢';
        break;
      case RiskLevel.medium:
        color = Colors.orange;
        emoji = '🟡';
        break;
      case RiskLevel.high:
        color = Colors.red;
        emoji = '🔴';
        break;
      case RiskLevel.extreme:
        color = Colors.purple;
        emoji = '⚠️';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 10),
      ),
    );
  }

  String _getRiskLevelDescription(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.low:
        return '안전한 위치';
      case RiskLevel.medium:
        return '일반적인 위치';
      case RiskLevel.high:
        return '위험한 위치';
      case RiskLevel.extreme:
        return '매우 위험한 위치';
    }
  }

  String _getRiskLevelText(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.low:
        return '낮음';
      case RiskLevel.medium:
        return '보통';
      case RiskLevel.high:
        return '높음';
      case RiskLevel.extreme:
        return '매우 높음';
    }
  }
}