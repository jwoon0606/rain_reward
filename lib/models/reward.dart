enum RewardType {
  savingsAccount('적금 상품', 'Drain Hero 적금 상품 가입권'),
  coupon('공구 쿠폰', '환경 보호 공구 할인 쿠폰'),
  characterDecoration('캐릭터 꾸미기', '캐릭터 꾸미기 아이템');

  final String title;
  final String description;

  const RewardType(this.title, this.description);
}

class Reward {
  final int? id;
  final RewardType type;
  final String name;
  final String description;
  final int requiredPoints;
  final String? imageUrl;
  final Map<String, dynamic>? metadata; // 추가 정보 (쿠폰 코드, 아이템 속성 등)
  final DateTime? redeemedAt;
  final bool isRedeemed;

  Reward({
    this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.requiredPoints,
    this.imageUrl,
    this.metadata,
    this.redeemedAt,
    this.isRedeemed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'name': name,
      'description': description,
      'requiredPoints': requiredPoints,
      'imageUrl': imageUrl,
      'metadata': metadata != null ? metadata.toString() : null,
      'redeemedAt': redeemedAt?.toIso8601String(),
      'isRedeemed': isRedeemed ? 1 : 0,
    };
  }

  factory Reward.fromMap(Map<String, dynamic> map) {
    return Reward(
      id: map['id'],
      type: RewardType.values[map['type']],
      name: map['name'],
      description: map['description'],
      requiredPoints: map['requiredPoints'],
      imageUrl: map['imageUrl'],
      metadata: map['metadata'] != null ? Map<String, dynamic>.from(map['metadata']) : null,
      redeemedAt: map['redeemedAt'] != null ? DateTime.parse(map['redeemedAt']) : null,
      isRedeemed: map['isRedeemed'] == 1,
    );
  }

  Reward copyWith({
    int? id,
    RewardType? type,
    String? name,
    String? description,
    int? requiredPoints,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    DateTime? redeemedAt,
    bool? isRedeemed,
  }) {
    return Reward(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      description: description ?? this.description,
      requiredPoints: requiredPoints ?? this.requiredPoints,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      isRedeemed: isRedeemed ?? this.isRedeemed,
    );
  }
}

// 미리 정의된 리워드 목록
class RewardCatalog {
  static List<Reward> getAvailableRewards() {
    return [
      // 적금 상품
      Reward(
        type: RewardType.savingsAccount,
        name: 'Drain Hero 적금 가입권',
        description: '연 5% 금리의 특별 적금 상품 가입 기회!\n환경 보호 활동에 대한 추가 우대 금리 제공',
        requiredPoints: 500,
        metadata: {
          'interestRate': '5.0%',
          'maxAmount': '5000000',
          'duration': '12개월',
        },
      ),

      // 할인 쿠폰들
      Reward(
        type: RewardType.coupon,
        name: '스타벅스 30% 할인 쿠폰',
        description: '전 메뉴 30% 할인 (1회 사용)',
        requiredPoints: 150,
        metadata: {
          'discountRate': '30%',
          'validDays': 30,
          'category': 'cafe',
          'brand': 'Starbucks',
        },
      ),
      Reward(
        type: RewardType.coupon,
        name: 'GS25 5,000원 할인 쿠폰',
        description: '10,000원 이상 구매시 5,000원 할인',
        requiredPoints: 100,
        metadata: {
          'discountAmount': '5000',
          'minPurchase': '10000',
          'validDays': 30,
          'category': 'convenience_store',
          'brand': 'GS25',
        },
      ),
      Reward(
        type: RewardType.coupon,
        name: '올리브영 40% 할인 쿠폰',
        description: '친환경 제품 40% 할인',
        requiredPoints: 200,
        metadata: {
          'discountRate': '40%',
          'validDays': 30,
          'category': 'beauty',
          'brand': 'OliveYoung',
        },
      ),
      Reward(
        type: RewardType.coupon,
        name: '배달의민족 10,000원 할인',
        description: '20,000원 이상 주문시 10,000원 할인',
        requiredPoints: 250,
        metadata: {
          'discountAmount': '10000',
          'minPurchase': '20000',
          'validDays': 14,
          'category': 'delivery',
          'brand': 'Baemin',
        },
      ),
      Reward(
        type: RewardType.coupon,
        name: 'CGV 영화 2인 관람권',
        description: '일반 2D 영화 2인 관람 가능',
        requiredPoints: 300,
        metadata: {
          'ticketCount': '2',
          'validDays': 60,
          'category': 'movie',
          'brand': 'CGV',
        },
      ),
      Reward(
        type: RewardType.coupon,
        name: '쿠팡 로켓배송 1개월 무료',
        description: '로켓와우 멤버십 1개월 무료 이용권',
        requiredPoints: 200,
        metadata: {
          'duration': '1개월',
          'validDays': 30,
          'category': 'shopping',
          'brand': 'Coupang',
        },
      ),

      // 캐릭터 꾸미기 패키지
      Reward(
        type: RewardType.characterDecoration,
        name: '캐릭터 꾸미기 스타터 팩',
        description: '기본 아이템 3종 세트\n(모자 + 액세서리 + 배경)',
        requiredPoints: 100,
        metadata: {
          'items': ['basic_hat', 'basic_wings', 'basic_background'],
          'itemCount': 3,
          'rarity': 'common',
        },
      ),
      Reward(
        type: RewardType.characterDecoration,
        name: '캐릭터 꾸미기 프리미엄 팩',
        description: '특별 아이템 5종 세트\n(황금 왕관 + 무지개 날개 + 빛나는 배경 등)',
        requiredPoints: 300,
        metadata: {
          'items': ['golden_crown', 'rainbow_wings', 'glow_background', 'sparkle_effect', 'special_badge'],
          'itemCount': 5,
          'rarity': 'premium',
        },
      ),
    ];
  }

  static Map<String, List<Reward>> getRewardsByCategory() {
    final allRewards = getAvailableRewards();
    return {
      '적금': allRewards.where((r) => r.type == RewardType.savingsAccount).toList(),
      '할인 쿠폰': allRewards.where((r) => r.type == RewardType.coupon).toList(),
      '캐릭터 꾸미기': allRewards.where((r) => r.type == RewardType.characterDecoration).toList(),
    };
  }
}