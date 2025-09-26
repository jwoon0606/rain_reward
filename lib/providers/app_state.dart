import 'package:flutter/foundation.dart';
import 'dart:math' as math;
import '../models/drain_record.dart';
import '../models/reward.dart';
import '../models/character_decoration.dart';
import '../services/database_service.dart';

class AppState extends ChangeNotifier {
  List<DrainRecord> _drainRecords = [];
  int _totalRewardPoints = 0;
  int _spentPoints = 0;
  bool _isLoading = false;
  List<Reward> _redeemedRewards = [];
  List<CharacterDecoration> _ownedDecorations = [];

  List<DrainRecord> get drainRecords => _drainRecords;
  int get totalRewardPoints => _totalRewardPoints;
  int get spentPoints => _spentPoints;
  int get availablePoints => _totalRewardPoints - _spentPoints;
  bool get isLoading => _isLoading;
  List<Reward> get redeemedRewards => _redeemedRewards;
  List<CharacterDecoration> get ownedDecorations => _ownedDecorations;

  final DatabaseService _databaseService = DatabaseService();

  Future<void> loadDrainRecords() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if running on web
      if (kIsWeb) {
        // For web, always regenerate test data to ensure risk levels are included
        _drainRecords.clear();  // Clear existing data
        _generateTestDrainRecordsInMemory();
        _totalRewardPoints = _drainRecords.fold(0, (sum, record) => sum + record.rewardPoints);
        if (_totalRewardPoints == 0) {
          _totalRewardPoints = 1000;
        }
      } else {
        // For mobile platforms, use database
        _drainRecords = await _databaseService.getAllDrainRecords();

        // 테스트 데이터가 없으면 생성
        if (_drainRecords.isEmpty) {
          await _generateTestDrainRecords();
          _drainRecords = await _databaseService.getAllDrainRecords();
        }

        _totalRewardPoints = _drainRecords.fold(0, (sum, record) => sum + record.rewardPoints);

        // 테스트용 포인트 추가 (1000 포인트)
        if (_totalRewardPoints == 0) {
          _totalRewardPoints = 1000; // 테스트용 초기 포인트
        }

        // Load user points
        final points = await _databaseService.getUserPoints();
        _spentPoints = points['spentPoints'] ?? 0;

        // Load redeemed rewards
        _redeemedRewards = await _databaseService.getAllRewards();

        // Load owned decorations
        _ownedDecorations = await _databaseService.getAllDecorations();
      }
    } catch (e) {
      print('Error loading data: $e');
      // If error occurs (especially on web), generate test data in memory
      if (_drainRecords.isEmpty) {
        _generateTestDrainRecordsInMemory();
        _totalRewardPoints = _drainRecords.fold(0, (sum, record) => sum + record.rewardPoints);
        if (_totalRewardPoints == 0) {
          _totalRewardPoints = 1000;
        }
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addDrainRecord(DrainRecord record) async {
    try {
      if (kIsWeb) {
        // For web, just add to memory
        _drainRecords.add(record);
        _totalRewardPoints += record.rewardPoints;
        notifyListeners();
        return true;
      } else {
        await _databaseService.insertDrainRecord(record);
        _drainRecords.add(record);
        _totalRewardPoints += record.rewardPoints;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Error adding drain record: $e');
      // Even if database fails, add to memory for web
      if (kIsWeb) {
        _drainRecords.add(record);
        _totalRewardPoints += record.rewardPoints;
        notifyListeners();
        return true;
      }
      return false;
    }
  }

  Future<bool> canAddRecordAtLocation(double latitude, double longitude) async {
    const double radiusKm = 0.1; // 100m radius
    const int daysSinceLimit = 2;

    try {
      List<DrainRecord> nearbyRecords = await _databaseService.getRecentRecordsNearLocation(
        latitude,
        longitude,
        radiusKm,
        daysSinceLimit,
      );
      return nearbyRecords.isEmpty;
    } catch (e) {
      print('Error checking location: $e');
      return true; // Allow if error occurs
    }
  }

  int calculateRewardPoints(bool isCleaned) {
    const int basePoints = 10;
    const int cleaningBonus = 20;

    return isCleaned ? basePoints + cleaningBonus : basePoints;
  }

  int calculateRewardPointsWithRisk(bool isCleaned, RiskLevel riskLevel) {
    // Base points for finding a drain
    const int basePoints = 10;
    // Bonus for cleaning
    const int cleaningBonus = 20;

    // Risk bonus points
    int riskBonus = 0;
    switch (riskLevel) {
      case RiskLevel.low:
        riskBonus = 5;
        break;
      case RiskLevel.medium:
        riskBonus = 10;
        break;
      case RiskLevel.high:
        riskBonus = 20;
        break;
      case RiskLevel.extreme:
        riskBonus = 30;
        break;
    }

    return basePoints + (isCleaned ? cleaningBonus : 0) + riskBonus;
  }

  Future<bool> redeemReward(Reward reward) async {
    if (availablePoints < reward.requiredPoints) {
      return false;
    }

    try {
      // Update spent points
      _spentPoints += reward.requiredPoints;
      await _databaseService.updateUserPoints(_totalRewardPoints, _spentPoints);

      // Save redeemed reward
      final redeemedReward = reward.copyWith(
        isRedeemed: true,
        redeemedAt: DateTime.now(),
      );
      await _databaseService.insertReward(redeemedReward);
      _redeemedRewards.add(redeemedReward);

      // If it's a character decoration, add to owned decorations
      if (reward.type == RewardType.characterDecoration) {
        final decoration = CharacterDecoration(
          name: reward.name,
          type: _getDecorationType(reward.metadata?['decorationType']),
          description: reward.description,
          properties: reward.metadata ?? {},
          acquiredAt: DateTime.now(),
        );
        await _databaseService.insertDecoration(decoration);
        _ownedDecorations.add(decoration);
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('Error redeeming reward: $e');
      return false;
    }
  }

  DecorationType _getDecorationType(String? type) {
    switch (type) {
      case 'hat':
        return DecorationType.hat;
      case 'accessory':
        return DecorationType.accessory;
      case 'background':
        return DecorationType.background;
      case 'effect':
        return DecorationType.effect;
      default:
        return DecorationType.accessory;
    }
  }

  Future<void> equipDecoration(CharacterDecoration decoration) async {
    try {
      // Unequip all decorations of the same type
      for (var deco in _ownedDecorations) {
        if (deco.type == decoration.type && deco.isEquipped) {
          final updated = deco.copyWith(isEquipped: false);
          await _databaseService.updateDecoration(updated);
          final index = _ownedDecorations.indexWhere((d) => d.id == deco.id);
          if (index != -1) {
            _ownedDecorations[index] = updated;
          }
        }
      }

      // Equip the new decoration
      final equipped = decoration.copyWith(isEquipped: true);
      await _databaseService.updateDecoration(equipped);
      final index = _ownedDecorations.indexWhere((d) => d.id == decoration.id);
      if (index != -1) {
        _ownedDecorations[index] = equipped;
      }

      notifyListeners();
    } catch (e) {
      print('Error equipping decoration: $e');
    }
  }

  List<CharacterDecoration> get equippedDecorations {
    return _ownedDecorations.where((d) => d.isEquipped).toList();
  }

  // 테스트용 포인트 추가 메서드
  void addTestPoints(int points) {
    _totalRewardPoints += points;
    notifyListeners();
  }

  // 커뮤니티 피드 관련
  List<DrainRecord> _communityFeedRecords = [];
  List<DrainRecord> get communityFeedRecords => _communityFeedRecords;

  Future<void> loadTestFeedData() async {
    try {
      if (kIsWeb) {
        // For web, use in-memory records
        _communityFeedRecords = List.from(_drainRecords);
        if (_communityFeedRecords.isEmpty) {
          _generateTestDrainRecordsInMemory();
          _communityFeedRecords = List.from(_drainRecords);
        }
      } else {
        // 데이터베이스에서 모든 기록 가져오기 (자신의 기록 포함)
        _communityFeedRecords = await _databaseService.getAllDrainRecords();
      }

      // 시간 순으로 정렬 (최신 순)
      _communityFeedRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      notifyListeners();
    } catch (e) {
      print('Error loading feed data: $e');
      // If error, use in-memory data
      _communityFeedRecords = List.from(_drainRecords);
      if (_communityFeedRecords.isEmpty) {
        _generateTestDrainRecordsInMemory();
        _communityFeedRecords = List.from(_drainRecords);
      }
      _communityFeedRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      notifyListeners();
    }
  }

  void toggleLike(DrainRecord record) {
    // Update in community feed records
    final feedIndex = _communityFeedRecords.indexWhere((r) => r.id == record.id);
    if (feedIndex != -1) {
      final updatedRecord = record.copyWith(
        isLiked: !record.isLiked,
        likes: record.isLiked ? record.likes - 1 : record.likes + 1,
      );
      _communityFeedRecords[feedIndex] = updatedRecord;
    }

    // Update in main drain records
    final mainIndex = _drainRecords.indexWhere((r) => r.id == record.id);
    if (mainIndex != -1) {
      final updatedRecord = record.copyWith(
        isLiked: !record.isLiked,
        likes: record.isLiked ? record.likes - 1 : record.likes + 1,
      );
      _drainRecords[mainIndex] = updatedRecord;
    }

    notifyListeners();
  }

  // 테스트용 하수구 기록 생성
  Future<void> _generateTestDrainRecords() async {
    final testData = [
      {'lat': 37.5665, 'lng': 126.9780, 'location': '서울시청 앞', 'user': '환경지킴이', 'cleaned': true, 'days': 0},
      {'lat': 37.5636, 'lng': 126.9762, 'location': '광화문역 2번출구', 'user': '그린히어로', 'cleaned': true, 'days': 1},
      {'lat': 37.5599, 'lng': 126.9751, 'location': '종로3가역 인근', 'user': '에코워리어', 'cleaned': false, 'days': 1},
      {'lat': 37.5700, 'lng': 127.0024, 'location': '안국역 3번출구', 'user': '청소왕', 'cleaned': true, 'days': 2},
      {'lat': 37.5511, 'lng': 126.9882, 'location': '남산타워 입구', 'user': '물방울요정', 'cleaned': false, 'days': 3},
      {'lat': 37.5172, 'lng': 127.0473, 'location': '강남역 1번출구', 'user': '하수구탐험가', 'cleaned': true, 'days': 3},
      {'lat': 37.5219, 'lng': 127.0411, 'location': '역삼역 주변', 'user': '지구지키미', 'cleaned': false, 'days': 4},
      {'lat': 37.4979, 'lng': 127.0276, 'location': '강남구청 앞', 'user': '클린마스터', 'cleaned': true, 'days': 5},
      {'lat': 37.5443, 'lng': 127.0557, 'location': '성수역 2호선', 'user': '환경수호자', 'cleaned': true, 'days': 6},
      {'lat': 37.5407, 'lng': 127.0706, 'location': '건대입구역', 'user': '그린파이터', 'cleaned': false, 'days': 7},
      {'lat': 37.5579, 'lng': 126.9237, 'location': '홍대입구역', 'user': '에코맨', 'cleaned': true, 'days': 8},
      {'lat': 37.5596, 'lng': 126.9421, 'location': '신촌역 3번출구', 'user': '청소대장', 'cleaned': false, 'days': 9},
      {'lat': 37.4849, 'lng': 126.9816, 'location': '사당역 4번출구', 'user': '물의정령', 'cleaned': true, 'days': 10},
      {'lat': 37.5311, 'lng': 126.9147, 'location': '여의도공원', 'user': '환경친구', 'cleaned': true, 'days': 11},
      {'lat': 37.5145, 'lng': 126.9077, 'location': '노량진역', 'user': '그린스타', 'cleaned': false, 'days': 12},
      {'lat': 37.5660, 'lng': 127.0789, 'location': '청량리역', 'user': '에코히어로', 'cleaned': true, 'days': 13},
      {'lat': 37.6065, 'lng': 127.0926, 'location': '노원역 7호선', 'user': '청소영웅', 'cleaned': false, 'days': 14},
      {'lat': 37.6542, 'lng': 127.0568, 'location': '도봉산역', 'user': '물방울전사', 'cleaned': true, 'days': 15},
      {'lat': 37.4767, 'lng': 126.9634, 'location': '신림역 2번출구', 'user': '환경전사', 'cleaned': true, 'days': 16},
      {'lat': 37.5953, 'lng': 126.9652, 'location': '경복궁역', 'user': '그린지킴이', 'cleaned': false, 'days': 17},
    ];

    for (var data in testData) {
      // Generate random risk level for test data
      final riskLevels = [RiskLevel.low, RiskLevel.medium, RiskLevel.high, RiskLevel.extreme];
      final randomRisk = riskLevels[math.Random().nextInt(riskLevels.length)];
      final isCleaned = data['cleaned'] as bool;
      final rewardPoints = calculateRewardPointsWithRisk(isCleaned, randomRisk);

      final record = DrainRecord(
        latitude: data['lat'] as double,
        longitude: data['lng'] as double,
        imagePath: '/test/image_${testData.indexOf(data)}.jpg',
        timestamp: DateTime.now().subtract(Duration(days: data['days'] as int)),
        isCleaned: isCleaned,
        rewardPoints: rewardPoints,
        userName: data['user'] as String,
        likes: math.Random().nextInt(30),
        isLiked: math.Random().nextBool(),
        location: data['location'] as String,
        riskLevel: randomRisk,
      );

      await _databaseService.insertDrainRecord(record);
    }

    print('테스트 데이터 20개 생성 완료');
  }

  // 웹용 메모리 기반 테스트 데이터 생성
  void _generateTestDrainRecordsInMemory() {
    final testData = [
      {'lat': 37.5665, 'lng': 126.9780, 'location': '서울시청 앞', 'user': '환경지킴이', 'cleaned': true, 'days': 0, 'risk': RiskLevel.low},
      {'lat': 37.5636, 'lng': 126.9762, 'location': '광화문역 2번출구', 'user': '그린히어로', 'cleaned': true, 'days': 1, 'risk': RiskLevel.medium},
      {'lat': 37.5599, 'lng': 126.9751, 'location': '종로3가역 인근', 'user': '에코워리어', 'cleaned': false, 'days': 1, 'risk': RiskLevel.high},
      {'lat': 37.5700, 'lng': 127.0024, 'location': '안국역 3번출구', 'user': '청소왕', 'cleaned': true, 'days': 2, 'risk': RiskLevel.extreme},
      {'lat': 37.5511, 'lng': 126.9882, 'location': '남산타워 입구', 'user': '물방울요정', 'cleaned': false, 'days': 3, 'risk': RiskLevel.low},
      {'lat': 37.5172, 'lng': 127.0473, 'location': '강남역 1번출구', 'user': '하수구탐험가', 'cleaned': true, 'days': 3, 'risk': RiskLevel.extreme},
      {'lat': 37.5219, 'lng': 127.0411, 'location': '역삼역 주변', 'user': '지구지키미', 'cleaned': false, 'days': 4, 'risk': RiskLevel.medium},
      {'lat': 37.4979, 'lng': 127.0276, 'location': '강남구청 앞', 'user': '클린마스터', 'cleaned': true, 'days': 5, 'risk': RiskLevel.low},
      {'lat': 37.5443, 'lng': 127.0557, 'location': '성수역 2호선', 'user': '환경수호자', 'cleaned': true, 'days': 6, 'risk': RiskLevel.high},
      {'lat': 37.5407, 'lng': 127.0706, 'location': '건대입구역', 'user': '그린파이터', 'cleaned': false, 'days': 7, 'risk': RiskLevel.medium},
      {'lat': 37.5579, 'lng': 126.9237, 'location': '홍대입구역', 'user': '에코맨', 'cleaned': true, 'days': 8, 'risk': RiskLevel.high},
      {'lat': 37.5596, 'lng': 126.9421, 'location': '신촌역 3번출구', 'user': '청소대장', 'cleaned': false, 'days': 9, 'risk': RiskLevel.extreme},
      {'lat': 37.4849, 'lng': 126.9816, 'location': '사당역 4번출구', 'user': '물의정령', 'cleaned': true, 'days': 10, 'risk': RiskLevel.medium},
      {'lat': 37.5311, 'lng': 126.9147, 'location': '여의도공원', 'user': '환경친구', 'cleaned': true, 'days': 11, 'risk': RiskLevel.low},
      {'lat': 37.5145, 'lng': 126.9077, 'location': '노량진역', 'user': '그린스타', 'cleaned': false, 'days': 12, 'risk': RiskLevel.high},
      {'lat': 37.5660, 'lng': 127.0789, 'location': '청량리역', 'user': '에코히어로', 'cleaned': true, 'days': 13, 'risk': RiskLevel.extreme},
      {'lat': 37.6065, 'lng': 127.0926, 'location': '노원역 7호선', 'user': '청소영웅', 'cleaned': false, 'days': 14, 'risk': RiskLevel.medium},
      {'lat': 37.6542, 'lng': 127.0568, 'location': '도봉산역', 'user': '물방울전사', 'cleaned': true, 'days': 15, 'risk': RiskLevel.low},
      {'lat': 37.4767, 'lng': 126.9634, 'location': '신림역 2번출구', 'user': '환경전사', 'cleaned': true, 'days': 16, 'risk': RiskLevel.high},
      {'lat': 37.5953, 'lng': 126.9652, 'location': '경복궁역', 'user': '그린지킴이', 'cleaned': false, 'days': 17, 'risk': RiskLevel.medium},
    ];

    int id = 1;
    for (var data in testData) {
      // Use predefined risk level from data
      final riskLevel = data['risk'] as RiskLevel;
      final isCleaned = data['cleaned'] as bool;
      final rewardPoints = calculateRewardPointsWithRisk(isCleaned, riskLevel);

      final record = DrainRecord(
        id: id++,
        latitude: data['lat'] as double,
        longitude: data['lng'] as double,
        imagePath: '/test/image_${testData.indexOf(data)}.jpg',
        timestamp: DateTime.now().subtract(Duration(days: data['days'] as int)),
        isCleaned: isCleaned,
        rewardPoints: rewardPoints,
        userName: data['user'] as String,
        likes: math.Random().nextInt(30),
        isLiked: math.Random().nextBool(),
        location: data['location'] as String,
        riskLevel: riskLevel,
      );

      _drainRecords.add(record);
    }

    print('웹용 테스트 데이터 20개 생성 완료');
  }
}