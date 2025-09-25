import 'package:flutter/material.dart';
import 'dart:math' as math;

enum DecorationType {
  hat('모자', Icons.ac_unit),
  accessory('액세서리', Icons.star),
  background('배경', Icons.wallpaper),
  effect('효과', Icons.auto_awesome);

  final String label;
  final IconData icon;

  const DecorationType(this.label, this.icon);
}

class CharacterDecoration {
  final int? id;
  final String name;
  final DecorationType type;
  final String description;
  final Map<String, dynamic> properties; // color, position, size 등
  final bool isEquipped;
  final DateTime? acquiredAt;

  CharacterDecoration({
    this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.properties,
    this.isEquipped = false,
    this.acquiredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'description': description,
      'properties': properties.toString(),
      'isEquipped': isEquipped ? 1 : 0,
      'acquiredAt': acquiredAt?.toIso8601String(),
    };
  }

  factory CharacterDecoration.fromMap(Map<String, dynamic> map) {
    return CharacterDecoration(
      id: map['id'],
      name: map['name'],
      type: DecorationType.values[map['type']],
      description: map['description'],
      properties: Map<String, dynamic>.from(map['properties']),
      isEquipped: map['isEquipped'] == 1,
      acquiredAt: map['acquiredAt'] != null ? DateTime.parse(map['acquiredAt']) : null,
    );
  }

  CharacterDecoration copyWith({
    int? id,
    String? name,
    DecorationType? type,
    String? description,
    Map<String, dynamic>? properties,
    bool? isEquipped,
    DateTime? acquiredAt,
  }) {
    return CharacterDecoration(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      properties: properties ?? this.properties,
      isEquipped: isEquipped ?? this.isEquipped,
      acquiredAt: acquiredAt ?? this.acquiredAt,
    );
  }

  // 장식 아이템을 위젯으로 렌더링
  Widget render({double size = 100}) {
    switch (type) {
      case DecorationType.hat:
        return _renderHat(size);
      case DecorationType.accessory:
        return _renderAccessory(size);
      case DecorationType.background:
        return _renderBackground(size);
      case DecorationType.effect:
        return _renderEffect(size);
    }
  }

  Widget _renderHat(double size) {
    final color = Color(properties['color'] ?? 0xFFFFD700);
    if (name == '황금 왕관') {
      return Container(
        width: size * 0.6,
        height: size * 0.3,
        child: Stack(
          children: [
            // 왕관 베이스
            Positioned(
              bottom: 0,
              child: Container(
                width: size * 0.6,
                height: size * 0.2,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size * 0.05),
                    topRight: Radius.circular(size * 0.05),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withOpacity(0.9),
                      color,
                    ],
                  ),
                ),
              ),
            ),
            // 왕관 포인트들
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _crownPoint(size * 0.15, color),
                _crownPoint(size * 0.2, color),
                _crownPoint(size * 0.15, color),
              ],
            ),
          ],
        ),
      );
    }
    return Container();
  }

  Widget _crownPoint(double height, Color color) {
    return Container(
      width: height * 0.6,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(height * 0.2),
          topRight: Radius.circular(height * 0.2),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withOpacity(0.8),
            color,
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: height * 0.3,
          height: height * 0.3,
          decoration: BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.5),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderAccessory(double size) {
    if (name == '무지개 날개') {
      return Container(
        width: size * 1.2,
        height: size * 0.6,
        child: CustomPaint(
          painter: WingsPainter(
            colors: [
              Colors.red,
              Colors.orange,
              Colors.yellow,
              Colors.green,
              Colors.blue,
              Colors.indigo,
              Colors.purple,
            ],
          ),
        ),
      );
    }
    return Container();
  }

  Widget _renderBackground(double size) {
    if (name == '빛나는 배경') {
      return Container(
        width: size * 1.5,
        height: size * 1.5,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.yellow.withOpacity(0.3),
              Colors.orange.withOpacity(0.2),
              Colors.transparent,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.yellow.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 10,
            ),
          ],
        ),
      );
    }
    return Container();
  }

  Widget _renderEffect(double size) {
    return Container(
      width: size,
      height: size,
      child: CustomPaint(
        painter: SparklesPainter(),
      ),
    );
  }
}

// 날개 그리기 Painter
class WingsPainter extends CustomPainter {
  final List<Color> colors;

  WingsPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // 왼쪽 날개
    final leftWingPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.2, size.height * 0.2,
        0, size.height * 0.3,
      )
      ..quadraticBezierTo(
        size.width * 0.1, size.height * 0.6,
        size.width * 0.3, size.height * 0.8,
      )
      ..close();

    // 오른쪽 날개
    final rightWingPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.8, size.height * 0.2,
        size.width, size.height * 0.3,
      )
      ..quadraticBezierTo(
        size.width * 0.9, size.height * 0.6,
        size.width * 0.7, size.height * 0.8,
      )
      ..close();

    // 그라데이션 적용
    final gradient = LinearGradient(
      colors: colors,
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    paint.shader = gradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    canvas.drawPath(leftWingPath, paint);
    canvas.drawPath(rightWingPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 반짝이 효과 Painter
class SparklesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.fill;

    // 여러 개의 작은 별 그리기
    final sparklePositions = [
      Offset(size.width * 0.2, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.3),
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.7, size.height * 0.8),
      Offset(size.width * 0.5, size.height * 0.1),
    ];

    for (final position in sparklePositions) {
      _drawSparkle(canvas, position, 5, paint);
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * (3.14159 / 180);
      final isLong = i % 2 == 0;
      final length = isLong ? radius : radius * 0.5;

      final endX = center.dx + length * math.cos(angle);
      final endY = center.dy + length * math.sin(angle);

      path.moveTo(center.dx, center.dy);
      path.lineTo(endX, endY);
    }

    canvas.drawPath(path, paint..strokeWidth = 1..style = PaintingStyle.stroke);
    canvas.drawCircle(center, radius * 0.2, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}