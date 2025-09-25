import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../providers/app_state.dart';
import '../models/user_character.dart';
import '../models/drain_record.dart';
import '../widgets/character_widget.dart';
import '../widgets/logo_widget.dart';
import 'camera_screen.dart';
import 'map_screen.dart';
import 'history_screen.dart';
import 'character_selection_screen.dart';
import 'rewards_screen.dart';
import 'community_feed_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  UserCharacter? _userCharacter;
  late AnimationController _floatController;
  late AnimationController _sparkleController;
  late Animation<double> _floatAnimation;
  late Animation<double> _sparkleAnimation;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    // 애니메이션 컨트롤러들
    _floatController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );
    _sparkleController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _sparkleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sparkleController, curve: Curves.easeInOut),
    );

    _floatController.repeat(reverse: true);
    _sparkleController.repeat();

    // 기본 캐릭터 설정 (나중에 저장된 캐릭터 로드)
    _userCharacter = UserCharacter(
      name: '그린이',
      characterType: 'pikmini',
      color: 'yellow',
      level: 1,
    );

    // 화면들 초기화
    _screens = [
      HomeTab(
        userCharacter: _userCharacter,
        onCharacterTap: _showCharacterSelection,
        floatAnimation: _floatAnimation,
        sparkleAnimation: _sparkleAnimation,
      ),
      const MapScreen(),
      const HistoryScreen(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadDrainRecords();
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedIndex == 0
        ? HomeTab(
            userCharacter: _userCharacter,
            onCharacterTap: _showCharacterSelection,
            floatAnimation: _floatAnimation,
            sparkleAnimation: _sparkleAnimation,
          )
        : _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.green[400],
            unselectedItemColor: Colors.grey[400],
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: '홈',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.map_rounded),
                label: '지도',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_rounded),
                label: '기록',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCharacterSelection() async {
    final result = await Navigator.of(context).push<UserCharacter>(
      MaterialPageRoute(
        builder: (context) => const CharacterSelectionScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        _userCharacter = result;
        // 화면들 다시 초기화
        _screens[0] = HomeTab(
          userCharacter: _userCharacter,
          onCharacterTap: _showCharacterSelection,
          floatAnimation: _floatAnimation,
          sparkleAnimation: _sparkleAnimation,
        );
      });
    }
  }
}

class HomeTab extends StatelessWidget {
  final UserCharacter? userCharacter;
  final VoidCallback onCharacterTap;
  final Animation<double> floatAnimation;
  final Animation<double> sparkleAnimation;

  const HomeTab({
    Key? key,
    this.userCharacter,
    required this.onCharacterTap,
    required this.floatAnimation,
    required this.sparkleAnimation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue[100]!,
            Colors.green[50]!,
            Colors.yellow[50]!,
          ],
        ),
      ),
      child: SafeArea(
        child: Consumer<AppState>(
          builder: (context, appState, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // 3D 로고
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        DrainRewardLogo(
                          size: 100,
                          animated: true,
                          showText: true,
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '안녕하세요 ',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '${userCharacter?.name ?? "익명"}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[600],
                              ),
                            ),
                            Text(
                              ' 지킴이님! 🌱',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 캐릭터 영역 (애니메이션)
                  GestureDetector(
                    onTap: onCharacterTap,
                    child: AnimatedBuilder(
                      animation: floatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, floatAnimation.value),
                          child: Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // 반짝이 효과
                                ...List.generate(5, (index) {
                                  return AnimatedBuilder(
                                    animation: sparkleAnimation,
                                    builder: (context, child) {
                                      final offset = Offset(
                                        30 * (index - 2) * sparkleAnimation.value,
                                        -20 + 10 * sparkleAnimation.value,
                                      );
                                      return Transform.translate(
                                        offset: offset,
                                        child: Opacity(
                                          opacity: (1 - sparkleAnimation.value),
                                          child: Icon(
                                            Icons.star,
                                            color: Colors.yellow[600],
                                            size: 12,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                                Column(
                                  children: [
                                    if (userCharacter != null)
                                      CharacterWidget(
                                        character: userCharacter!,
                                        size: 120,
                                        showStats: true,
                                      )
                                    else
                                      Column(
                                        children: [
                                          Container(
                                            width: 120,
                                            height: 120,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius: BorderRadius.circular(60),
                                              border: Border.all(
                                                color: Colors.grey[400]!,
                                                width: 2,
                                                style: BorderStyle.solid,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.add,
                                              size: 40,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                          SizedBox(height: 12),
                                          Text(
                                            '환경 지킴이를 만들어보세요!',
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 통계 카드들
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onLongPress: () {
                            // 테스트용: 길게 누르면 500 포인트 추가
                            appState.addTestPoints(500);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('테스트 포인트 +500 추가!'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: _buildStatCard(
                            title: '사용 가능 포인트',
                            value: '${appState.availablePoints}',
                            subtitle: '포인트',
                            color: Colors.blue[300]!,
                            icon: Icons.stars_rounded,
                            progress: (appState.availablePoints % 100) / 100,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          title: '누적 활동',
                          value: '${appState.drainRecords.length}',
                          subtitle: '번의 도움',
                          color: Colors.green[300]!,
                          icon: Icons.favorite_rounded,
                          progress: null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 액션 버튼들
                  Column(
                    children: [
                      _buildActionButton(
                        context: context,
                        title: '하수구 촬영하기',
                        subtitle: '막힌 곳을 발견했어요!',
                        color: Colors.orange[300]!,
                        icon: Icons.camera_alt_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CameraScreen(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 12),
                      _buildActionButton(
                        context: context,
                        title: '리워드 샵',
                        subtitle: '포인트를 사용해 보상을 받으세요!',
                        color: Colors.purple[300]!,
                        icon: Icons.card_giftcard_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const RewardsScreen(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 12),
                      _buildActionButton(
                        context: context,
                        title: '커뮤니티 피드',
                        subtitle: '다른 사람들의 활동을 구경해요',
                        color: Colors.teal[300]!,
                        icon: Icons.photo_library_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CommunityFeedScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 촬영 기록 섹션
                  if (appState.drainRecords.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '최근 촬영 기록',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const CommunityFeedScreen(),
                                ),
                              );
                            },
                            child: Text(
                              '모두 보기 >',
                              style: TextStyle(
                                color: Colors.blue[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2열 그리드 뷰
                    Container(
                      height: 400, // 고정 높이 설정
                      child: GridView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.0,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: appState.drainRecords.length > 4 ? 4 : appState.drainRecords.length,
                        itemBuilder: (context, index) {
                          final record = appState.drainRecords[index];
                          return _buildPhotoCard(context, record);
                        },
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],

                  // 하찮은 안내 메시지
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.yellow[100],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.yellow[300]!, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '🌱 작은 실천이 지구를 살려요',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          '막힌 하수구를 발견하고 사진으로 신고해주세요\n청소까지 하면 환경을 더 깨끗하게 만들 수 있어요!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
    double? progress,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          if (progress != null) ...[
            SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey[400],
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, DrainRecord record) {
    return Container(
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
            // 이미지 (전체 영역 클릭 시 피드로 이동)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CommunityFeedScreen(),
                    ),
                  );
                },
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

            // 좋아요 버튼
            Positioned(
              bottom: 8,
              left: 8,
              child: GestureDetector(
                onTap: () {
                  // 좋아요 토글
                  context.read<AppState>().toggleLike(record);
                },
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
          size: 40,
          color: colors[index],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction,
                size: 64,
                color: Colors.orange[300],
              ),
              SizedBox(height: 16),
              Text(
                '준비 중이에요! 🌱',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 8),
              Text(
                '곧 멋진 기능으로 찾아올게요!',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                '기대할게요!',
                style: TextStyle(color: Colors.green[400]),
              ),
            ),
          ],
        );
      },
    );
  }
}