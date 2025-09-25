import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:math' as math;
import '../providers/app_state.dart';
import '../models/drain_record.dart';
import 'package:intl/intl.dart';

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({Key? key}) : super(key: key);

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> with SingleTickerProviderStateMixin {
  late AnimationController _heartAnimController;
  Set<int> _animatingLikes = {};

  @override
  void initState() {
    super.initState();
    _heartAnimController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // 테스트 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadTestFeedData();
    });
  }

  @override
  void dispose() {
    _heartAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue[50]!,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 헤더
              _buildHeader(),

              // 피드
              Expanded(
                child: Consumer<AppState>(
                  builder: (context, appState, child) {
                    final feedRecords = appState.communityFeedRecords;

                    if (feedRecords.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.photo_library_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '아직 게시된 사진이 없어요',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await appState.loadTestFeedData();
                      },
                      child: GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.0,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: feedRecords.length,
                        itemBuilder: (context, index) {
                          final record = feedRecords[index];
                          return _buildSimpleFeedCard(record);
                        },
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

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          const Text(
            '커뮤니티 피드',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.eco,
                  size: 16,
                  color: Colors.green[700],
                ),
                const SizedBox(width: 4),
                Consumer<AppState>(
                  builder: (context, appState, child) {
                    return Text(
                      '${appState.communityFeedRecords.length}개',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(DrainRecord record) {
    final isAnimating = _animatingLikes.contains(record.id);

    return GestureDetector(
      onDoubleTap: () => _handleLike(record),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                      ),
                      child: _buildImage(record),
                    ),
                  ),

                  // 청소 완료 배지
                  if (record.isCleaned)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 2),
                            Text(
                              '청소완료',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 좋아요 애니메이션
                  if (isAnimating)
                    Center(
                      child: TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 300),
                        tween: Tween(begin: 0.0, end: 1.0),
                        onEnd: () {
                          setState(() {
                            _animatingLikes.remove(record.id);
                          });
                        },
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value > 0.5 ? 2 - value : value * 2,
                            child: Opacity(
                              opacity: value > 0.5 ? 2 - value * 2 : 1,
                              child: const Icon(
                                Icons.favorite,
                                color: Colors.red,
                                size: 60,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            // 정보 섹션
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 사용자 정보
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: _getUserColor(record.userName),
                        child: Text(
                          record.userName.isNotEmpty ? record.userName[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (record.location != null)
                              Text(
                                record.location!,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // 좋아요 & 시간
                  Row(
                    children: [
                      // 좋아요 버튼
                      InkWell(
                        onTap: () => _handleLike(record),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: record.isLiked ? Colors.red[50] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                record.isLiked ? Icons.favorite : Icons.favorite_border,
                                size: 16,
                                color: record.isLiked ? Colors.red : Colors.grey[700],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${record.likes}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: record.isLiked ? Colors.red : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(),

                      // 시간
                      Text(
                        _getTimeAgo(record.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(DrainRecord record) {
    // 실제 이미지가 있으면 표시
    if (record.imagePath.isNotEmpty && File(record.imagePath).existsSync()) {
      return Image.file(
        File(record.imagePath),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    // 테스트용 플레이스홀더 이미지
    final testImages = [
      Icons.water_drop,
      Icons.water,
      Icons.waves,
      Icons.water_damage,
      Icons.shower,
    ];

    final colors = [
      Colors.blue,
      Colors.teal,
      Colors.cyan,
      Colors.indigo,
      Colors.lightBlue,
    ];

    final index = (record.id ?? 0) % testImages.length;

    return Container(
      color: colors[index].withOpacity(0.1),
      child: Center(
        child: Icon(
          testImages[index],
          size: 60,
          color: colors[index],
        ),
      ),
    );
  }

  Color _getUserColor(String userName) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    final hash = userName.hashCode;
    return colors[hash.abs() % colors.length];
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 7) {
      return DateFormat('MM/dd').format(timestamp);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }

  void _handleLike(DrainRecord record) {
    setState(() {
      _animatingLikes.add(record.id ?? 0);
    });

    context.read<AppState>().toggleLike(record);
  }

  Widget _buildSimpleFeedCard(DrainRecord record) {
    final isAnimating = _animatingLikes.contains(record.id);

    return GestureDetector(
      onDoubleTap: () => _handleLike(record),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // 이미지
              Positioned.fill(
                child: _buildImage(record),
              ),

              // 청소 완료 배지
              if (record.isCleaned)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),

              // 좋아요 수
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        record.isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 14,
                        color: record.isLiked ? Colors.red : Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${record.likes}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 좋아요 애니메이션
              if (isAnimating)
                Center(
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 300),
                    tween: Tween(begin: 0.0, end: 1.0),
                    onEnd: () {
                      setState(() {
                        _animatingLikes.remove(record.id);
                      });
                    },
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value > 0.5 ? 2 - value : value * 2,
                        child: Opacity(
                          opacity: value > 0.5 ? 2 - value * 2 : 1,
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 50,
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
}