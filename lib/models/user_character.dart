class UserCharacter {
  final int? id;
  final String name;
  final String characterType; // 'pikmini', 'chubby', 'sleepy', 'excited'
  final String color; // 'yellow', 'red', 'blue', 'green', 'purple'
  final int level;
  final int experience;
  final DateTime createdAt;

  UserCharacter({
    this.id,
    required this.name,
    required this.characterType,
    required this.color,
    this.level = 1,
    this.experience = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'characterType': characterType,
      'color': color,
      'level': level,
      'experience': experience,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserCharacter.fromMap(Map<String, dynamic> map) {
    return UserCharacter(
      id: map['id'],
      name: map['name'],
      characterType: map['characterType'],
      color: map['color'],
      level: map['level'] ?? 1,
      experience: map['experience'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  UserCharacter copyWith({
    int? id,
    String? name,
    String? characterType,
    String? color,
    int? level,
    int? experience,
    DateTime? createdAt,
  }) {
    return UserCharacter(
      id: id ?? this.id,
      name: name ?? this.name,
      characterType: characterType ?? this.characterType,
      color: color ?? this.color,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // 다음 레벨까지 필요한 경험치
  int get experienceToNextLevel => level * 100;

  // 현재 레벨 진행도 (0.0 ~ 1.0)
  double get levelProgress {
    int currentLevelExp = experience % (level * 100);
    return currentLevelExp / experienceToNextLevel;
  }

  // 레벨업 체크
  bool shouldLevelUp() {
    return experience >= experienceToNextLevel;
  }

  // 경험치 추가
  UserCharacter addExperience(int exp) {
    int newExperience = experience + exp;
    int newLevel = level;

    // 레벨업 계산
    while (newExperience >= newLevel * 100) {
      newExperience -= newLevel * 100;
      newLevel++;
    }

    return copyWith(
      level: newLevel,
      experience: newExperience,
    );
  }
}