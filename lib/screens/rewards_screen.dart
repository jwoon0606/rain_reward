import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/reward.dart';
import '../providers/app_state.dart';
import 'dart:math' as math;

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({Key? key}) : super(key: key);

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Map<String, List<Reward>> rewardsByCategory = RewardCatalog.getRewardsByCategory();
  String selectedCategory = '할인 쿠폰';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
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
              Colors.purple[100]!,
              Colors.blue[50]!,
              Colors.green[50]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<AppState>(
            builder: (context, appState, child) {
              final availablePoints = appState.availablePoints;

              return CustomScrollView(
                slivers: [
                  // 헤더
                  SliverAppBar(
                    expandedHeight: 200,
                    floating: false,
                    pinned: true,
                    backgroundColor: Colors.transparent,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.card_giftcard,
                              size: 50,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              '리워드 샵',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.stars,
                                    color: Colors.orange[600],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$availablePoints 포인트',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 카테고리 선택 탭
                  SliverToBoxAdapter(
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: rewardsByCategory.keys.map((category) {
                          final isSelected = category == selectedCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: ChoiceChip(
                              label: Text(
                                category,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.grey[700],
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: _getCategoryColor(category),
                              backgroundColor: Colors.grey[200],
                              onSelected: (selected) {
                                setState(() {
                                  selectedCategory = category;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // 리워드 카테고리 헤더
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            _getCategoryIcon(selectedCategory),
                            color: _getCategoryColor(selectedCategory),
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            selectedCategory,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(selectedCategory).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${rewardsByCategory[selectedCategory]?.length ?? 0}개',
                              style: TextStyle(
                                fontSize: 14,
                                color: _getCategoryColor(selectedCategory),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 리워드 리스트
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final categoryRewards = rewardsByCategory[selectedCategory] ?? [];
                          if (index >= categoryRewards.length) return null;

                          final reward = categoryRewards[index];
                          final canAfford = availablePoints >= reward.requiredPoints;

                          return _buildRewardCard(
                            reward: reward,
                            canAfford: canAfford,
                            onTap: () => _showRewardDetail(context, reward, canAfford),
                          );
                        },
                        childCount: rewardsByCategory[selectedCategory]?.length ?? 0,
                      ),
                    ),
                  ),

                  // 하단 여백
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 100),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRewardCard({
    required Reward reward,
    required bool canAfford,
    required VoidCallback onTap,
  }) {
    Color categoryColor;
    IconData categoryIcon;

    switch (reward.type) {
      case RewardType.savingsAccount:
        categoryColor = Colors.blue[600]!;
        categoryIcon = Icons.account_balance;
        break;
      case RewardType.coupon:
        categoryColor = Colors.green[600]!;
        categoryIcon = Icons.local_offer;
        break;
      case RewardType.characterDecoration:
        categoryColor = Colors.purple[600]!;
        categoryIcon = Icons.palette;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: categoryColor.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 카드 내용
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // 아이콘
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      categoryIcon,
                      size: 35,
                      color: categoryColor,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // 정보
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reward.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reward.type.title,
                          style: TextStyle(
                            fontSize: 14,
                            color: categoryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.stars,
                              size: 18,
                              color: canAfford ? Colors.orange : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${reward.requiredPoints} 포인트',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: canAfford ? Colors.orange[600] : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 화살표
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                ],
              ),
            ),

            // 특별 효과 (적금 상품인 경우)
            if (reward.type == RewardType.savingsAccount)
              Positioned(
                top: 10,
                right: 10,
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'HOT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // 부족한 포인트 표시
            if (!canAfford)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${reward.requiredPoints - context.read<AppState>().availablePoints} 포인트 부족',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showRewardDetail(BuildContext context, Reward reward, bool canAfford) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 핸들
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 리워드 정보
                    _buildDetailHeader(reward),
                    const SizedBox(height: 20),

                    // 설명
                    Text(
                      '상품 설명',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      reward.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // 추가 정보
                    if (reward.metadata != null)
                      _buildMetadataInfo(reward),

                    const SizedBox(height: 30),

                    // 교환 버튼
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: canAfford
                            ? () => _confirmRedeem(context, reward)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canAfford
                              ? _getRewardColor(reward.type)
                              : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: canAfford ? 5 : 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              canAfford ? Icons.check_circle : Icons.lock,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              canAfford
                                  ? '${reward.requiredPoints} 포인트로 교환하기'
                                  : '포인트가 부족합니다',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailHeader(Reward reward) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getRewardColor(reward.type).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            _getRewardIcon(reward.type),
            size: 50,
            color: _getRewardColor(reward.type),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getRewardColor(reward.type),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    reward.type.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataInfo(Reward reward) {
    final metadata = reward.metadata!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '상품 상세 정보',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 10),
          ...metadata.entries.map((entry) {
            String label = _getMetadataLabel(entry.key);
            String value = entry.value.toString();

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.green[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$label: ',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  String _getMetadataLabel(String key) {
    switch (key) {
      case 'interestRate':
        return '금리';
      case 'maxAmount':
        return '최대 한도';
      case 'duration':
        return '기간';
      case 'discountRate':
        return '할인율';
      case 'discountAmount':
        return '할인 금액';
      case 'minPurchase':
        return '최소 구매';
      case 'validDays':
        return '유효기간';
      case 'category':
        return '카테고리';
      case 'brand':
        return '브랜드';
      case 'ticketCount':
        return '수량';
      case 'itemCount':
        return '아이템 개수';
      case 'rarity':
        return '희귀도';
      default:
        return key;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case '적금':
        return Colors.blue[600]!;
      case '할인 쿠폰':
        return Colors.green[600]!;
      case '캐릭터 꾸미기':
        return Colors.purple[600]!;
      default:
        return Colors.grey[600]!;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case '적금':
        return Icons.account_balance;
      case '할인 쿠폰':
        return Icons.local_offer;
      case '캐릭터 꾸미기':
        return Icons.palette;
      default:
        return Icons.card_giftcard;
    }
  }

  Color _getRewardColor(RewardType type) {
    switch (type) {
      case RewardType.savingsAccount:
        return Colors.blue[600]!;
      case RewardType.coupon:
        return Colors.green[600]!;
      case RewardType.characterDecoration:
        return Colors.purple[600]!;
    }
  }

  IconData _getRewardIcon(RewardType type) {
    switch (type) {
      case RewardType.savingsAccount:
        return Icons.account_balance;
      case RewardType.coupon:
        return Icons.local_offer;
      case RewardType.characterDecoration:
        return Icons.palette;
    }
  }

  void _confirmRedeem(BuildContext context, Reward reward) {
    HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('리워드 교환 확인'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reward.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${reward.requiredPoints} 포인트를 사용하여 교환하시겠습니까?',
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange[800],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '교환 후에는 취소할 수 없습니다.',
                      style: TextStyle(
                        color: Colors.orange[800],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              '취소',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _redeemReward(context, reward);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _getRewardColor(reward.type),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('교환하기'),
          ),
        ],
      ),
    );
  }

  void _redeemReward(BuildContext context, Reward reward) async {
    final appState = context.read<AppState>();

    final success = await appState.redeemReward(reward);

    if (success) {
      _showSuccessAnimation(context, reward);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('리워드 교환에 실패했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessAnimation(BuildContext context, Reward reward) {
    Navigator.of(context).pop(); // Close bottom sheet

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.of(context).pop();
          _showRewardDetails(context, reward);
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 50,
                    color: Colors.green[600],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '교환 성공!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  reward.name,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRewardDetails(BuildContext context, Reward reward) {
    if (reward.type == RewardType.coupon) {
      // 쿠폰 코드 생성 및 표시
      final couponCode = _generateCouponCode();
      final brand = reward.metadata?['brand'] ?? '';
      _showCouponDialog(context, couponCode, brand);
    } else if (reward.type == RewardType.savingsAccount) {
      // 적금 가입 안내
      _showSavingsAccountDialog(context);
    } else if (reward.type == RewardType.characterDecoration) {
      // 캐릭터 꾸미기 아이템 적용
      final itemCount = reward.metadata?['itemCount'] ?? 1;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('캐릭터 꾸미기 ${itemCount}종 세트가 인벤토리에 추가되었습니다!'),
          backgroundColor: Colors.purple,
        ),
      );
    }
  }

  String _generateCouponCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = math.Random();
    return List.generate(12, (index) {
      if (index > 0 && index % 4 == 0) {
        return '-${chars[random.nextInt(chars.length)]}';
      }
      return chars[random.nextInt(chars.length)];
    }).join('');
  }

  void _showCouponDialog(BuildContext context, String code, String brand) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text('$brand 쿠폰 코드'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Colors.green[300]!,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.local_offer,
                    size: 40,
                    color: Colors.green[600],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    code,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('쿠폰 코드가 복사되었습니다!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('복사하기'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '쿠폰 코드를 안전한 곳에 저장해주세요.\n한 번 닫으면 다시 확인할 수 없습니다.',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _showSavingsAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Drain Hero 적금 가입 안내'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.account_balance,
                    size: 50,
                    color: Colors.blue[600],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    '축하합니다!\n적금 가입권이 발급되었습니다.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '가까운 은행 지점을 방문하시거나\n모바일 앱에서 가입하실 수 있습니다.\n\n가입 코드: DH2024-${math.Random().nextInt(9999).toString().padLeft(4, '0')}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              '나중에',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('가입 정보가 이메일로 전송되었습니다!'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('이메일로 받기'),
          ),
        ],
      ),
    );
  }
}