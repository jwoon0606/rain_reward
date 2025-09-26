enum RiskLevel {
  low,    // 낮음: 안전한 위치 (+5 추가 포인트)
  medium, // 보통: 일반적인 위치 (+10 추가 포인트)
  high,   // 높음: 위험한 위치 (+20 추가 포인트)
  extreme // 매우 높음: 매우 위험한 위치 (+30 추가 포인트)
}

class DrainRecord {
  final int? id;
  final double latitude;
  final double longitude;
  final String imagePath;
  final DateTime timestamp;
  final bool isCleaned;
  final int rewardPoints;
  final String userName;
  final int likes;
  final bool isLiked;
  final String? location;
  final RiskLevel riskLevel;

  DrainRecord({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.imagePath,
    required this.timestamp,
    required this.isCleaned,
    required this.rewardPoints,
    this.userName = '익명',
    this.likes = 0,
    this.isLiked = false,
    this.location,
    this.riskLevel = RiskLevel.medium,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'imagePath': imagePath,
      'timestamp': timestamp.toIso8601String(),
      'isCleaned': isCleaned ? 1 : 0,
      'rewardPoints': rewardPoints,
      'userName': userName,
      'likes': likes,
      'isLiked': isLiked ? 1 : 0,
      'location': location,
      'riskLevel': riskLevel.index,
    };
  }

  factory DrainRecord.fromMap(Map<String, dynamic> map) {
    return DrainRecord(
      id: map['id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      imagePath: map['imagePath'],
      timestamp: DateTime.parse(map['timestamp']),
      isCleaned: map['isCleaned'] == 1,
      rewardPoints: map['rewardPoints'],
      userName: map['userName'] ?? '익명',
      likes: map['likes'] ?? 0,
      isLiked: (map['isLiked'] ?? 0) == 1,
      location: map['location'],
      riskLevel: RiskLevel.values[map['riskLevel'] ?? 1],
    );
  }

  DrainRecord copyWith({
    int? id,
    double? latitude,
    double? longitude,
    String? imagePath,
    DateTime? timestamp,
    bool? isCleaned,
    int? rewardPoints,
    String? userName,
    int? likes,
    bool? isLiked,
    String? location,
    RiskLevel? riskLevel,
  }) {
    return DrainRecord(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imagePath: imagePath ?? this.imagePath,
      timestamp: timestamp ?? this.timestamp,
      isCleaned: isCleaned ?? this.isCleaned,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      userName: userName ?? this.userName,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      location: location ?? this.location,
      riskLevel: riskLevel ?? this.riskLevel,
    );
  }
}