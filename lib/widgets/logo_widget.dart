import 'package:flutter/material.dart';
import 'dart:math' as math;

class DrainRewardLogo extends StatefulWidget {
  final double size;
  final bool animated;
  final bool showText;

  const DrainRewardLogo({
    Key? key,
    this.size = 120,
    this.animated = true,
    this.showText = true,
  }) : super(key: key);

  @override
  State<DrainRewardLogo> createState() => _DrainRewardLogoState();
}

class _DrainRewardLogoState extends State<DrainRewardLogo>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _rainController;

  late Animation<double> _bounceAnimation;
  late Animation<double> _rainAnimation;

  @override
  void initState() {
    super.initState();

    if (widget.animated) {
      _bounceController = AnimationController(
        duration: Duration(milliseconds: 2000),
        vsync: this,
      );

      _rainController = AnimationController(
        duration: Duration(milliseconds: 3000),
        vsync: this,
      );

      _bounceAnimation = Tween<double>(
        begin: -2.0,
        end: 2.0,
      ).animate(CurvedAnimation(
        parent: _bounceController,
        curve: Curves.easeInOut,
      ));

      _rainAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _rainController,
        curve: Curves.linear,
      ));

      _bounceController.repeat(reverse: true);
      _rainController.repeat();
    }
  }

  @override
  void dispose() {
    if (widget.animated) {
      _bounceController.dispose();
      _rainController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size * 1.5,
          height: widget.size,
          child: widget.animated
              ? AnimatedBuilder(
                  animation: Listenable.merge([
                    _bounceAnimation,
                    _rainAnimation,
                  ]),
                  builder: (context, child) {
                    return _buildTeamWorkScene();
                  },
                )
              : _buildTeamWorkScene(),
        ),

        if (widget.showText) ...[
          SizedBox(height: 12),
          _build3DText(),
        ],
      ],
    );
  }

  Widget _buildTeamWorkScene() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 바닥 플랫폼
        Positioned(
          bottom: 0,
          child: Container(
            width: widget.size * 1.3,
            height: widget.size * 0.15,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFD4A574),
                  Color(0xFFB8936A),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
        ),

        // 하수구 격자
        Positioned(
          bottom: widget.size * 0.12,
          child: Container(
            width: widget.size * 0.6,
            height: widget.size * 0.3,
            decoration: BoxDecoration(
              color: Color(0xFF5D4E37),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 4,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: CustomPaint(
              painter: DrainGratePainter(),
            ),
          ),
        ),

        // 물 웅덩이 효과
        Positioned(
          bottom: widget.size * 0.05,
          child: Container(
            width: widget.size * 0.8,
            height: widget.size * 0.08,
            decoration: BoxDecoration(
              color: Color(0xFF42A5F5).withOpacity(0.6),
              borderRadius: BorderRadius.circular(widget.size * 0.04),
            ),
          ),
        ),

        // 녹색 캐릭터 (왼쪽)
        Positioned(
          left: widget.size * 0.1,
          bottom: widget.size * 0.15,
          child: Transform.translate(
            offset: widget.animated ? Offset(0, _bounceAnimation.value * 0.5) : Offset.zero,
            child: _buildCharacter(
              color: Color(0xFF81C784),
              leafType: 'leaf',
            ),
          ),
        ),

        // 파란색 캐릭터 (가운데 - 우산)
        Positioned(
          bottom: widget.size * 0.15,
          child: Transform.translate(
            offset: widget.animated ? Offset(0, _bounceAnimation.value) : Offset.zero,
            child: _buildCharacter(
              color: Color(0xFF42A5F5),
              leafType: 'umbrella',
            ),
          ),
        ),

        // 주황색 캐릭터 (오른쪽)
        Positioned(
          right: widget.size * 0.1,
          bottom: widget.size * 0.15,
          child: Transform.translate(
            offset: widget.animated ? Offset(0, _bounceAnimation.value * 0.3) : Offset.zero,
            child: _buildCharacter(
              color: Color(0xFFFFB74D),
              leafType: 'leaf',
            ),
          ),
        ),

        // 빗방울 효과
        if (widget.animated) ..._buildRainDrops(),
      ],
    );
  }

  Widget _buildCharacter({required Color color, required String leafType}) {
    return Container(
      width: widget.size * 0.25,
      height: widget.size * 0.4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 캐릭터 몸체
          Positioned(
            bottom: 0,
            child: Container(
              width: widget.size * 0.2,
              height: widget.size * 0.25,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    color.withOpacity(0.9),
                    color,
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(widget.size * 0.1),
                  bottom: Radius.circular(widget.size * 0.03),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // 3D 하이라이트
                  Positioned(
                    top: widget.size * 0.03,
                    left: widget.size * 0.03,
                    child: Container(
                      width: widget.size * 0.06,
                      height: widget.size * 0.04,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  // 눈
                  Positioned(
                    top: widget.size * 0.06,
                    left: widget.size * 0.05,
                    child: Row(
                      children: [
                        _buildEye(),
                        SizedBox(width: widget.size * 0.02),
                        _buildEye(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 잎사귀/우산
          Positioned(
            top: 0,
            child: leafType == 'umbrella'
              ? _buildUmbrella(color)
              : _buildLeaf(color),
          ),
        ],
      ),
    );
  }

  Widget _buildEye() {
    return Container(
      width: widget.size * 0.025,
      height: widget.size * 0.025,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 1,
            offset: Offset(0.5, 0.5),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: widget.size * 0.015,
          height: widget.size * 0.015,
          decoration: BoxDecoration(
            color: Colors.black87,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildLeaf(Color baseColor) {
    return Container(
      width: widget.size * 0.15,
      height: widget.size * 0.12,
      child: CustomPaint(
        painter: LeafPainter(baseColor),
      ),
    );
  }

  Widget _buildUmbrella(Color baseColor) {
    return Container(
      width: widget.size * 0.2,
      height: widget.size * 0.12,
      child: Stack(
        children: [
          // 우산 몸체
          Positioned(
            top: 0,
            child: Container(
              width: widget.size * 0.2,
              height: widget.size * 0.08,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4FC3F7),
                    baseColor,
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(widget.size * 0.1),
                  topRight: Radius.circular(widget.size * 0.1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 3,
                    offset: Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
          // 우산 손잡이
          Positioned(
            top: widget.size * 0.06,
            left: widget.size * 0.095,
            child: Container(
              width: widget.size * 0.01,
              height: widget.size * 0.06,
              decoration: BoxDecoration(
                color: Color(0xFF8D6E63),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRainDrops() {
    List<Widget> raindrops = [];

    for (int i = 0; i < 6; i++) {
      double leftPosition = (widget.size * 0.2) + (i * widget.size * 0.2);
      double animationOffset = (i * 0.3) % 1.0;

      raindrops.add(
        Positioned(
          left: leftPosition,
          top: (widget.size * 0.1) +
              ((widget.size * 0.3) * ((_rainAnimation.value + animationOffset) % 1.0)),
          child: Container(
            width: 3,
            height: 8,
            decoration: BoxDecoration(
              color: Color(0xFF81C784).withOpacity(0.6),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(1.5),
                bottom: Radius.circular(3),
              ),
            ),
          ),
        ),
      );
    }

    return raindrops;
  }

  Widget _build3DText() {
    return Stack(
      children: [
        // 그림자 텍스트
        Positioned(
          top: 2,
          left: 2,
          child: Text(
            'DRAIN REWARD',
            style: TextStyle(
              fontSize: widget.size * 0.12,
              fontWeight: FontWeight.bold,
              color: Colors.black.withOpacity(0.3),
              letterSpacing: 1.5,
            ),
          ),
        ),
        // 메인 텍스트
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Color(0xFF81C784),
              Color(0xFF42A5F5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            'DRAIN REWARD',
            style: TextStyle(
              fontSize: widget.size * 0.12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
              shadows: [
                Shadow(
                  color: Colors.white.withOpacity(0.5),
                  offset: Offset(-1, -1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// 하수구 격자 페인터
class DrainGratePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF3E2723)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // 세로줄
    for (int i = 1; i < 6; i++) {
      double x = (size.width / 6) * i;
      canvas.drawLine(
        Offset(x, size.height * 0.2),
        Offset(x, size.height * 0.8),
        paint,
      );
    }

    // 가로줄
    for (int i = 1; i < 4; i++) {
      double y = (size.height / 4) * i;
      canvas.drawLine(
        Offset(size.width * 0.1, y),
        Offset(size.width * 0.9, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 잎사귀 페인터
class LeafPainter extends CustomPainter {
  final Color color;

  LeafPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color(0xFF8BC34A),
          color,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();

    // 잎사귀 모양
    path.moveTo(size.width * 0.5, 0);
    path.quadraticBezierTo(
      size.width * 0.8, size.height * 0.3,
      size.width * 0.5, size.height * 0.8,
    );
    path.quadraticBezierTo(
      size.width * 0.2, size.height * 0.3,
      size.width * 0.5, 0,
    );

    canvas.drawPath(path, paint);

    // 잎맥
    final veinPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.1),
      Offset(size.width * 0.5, size.height * 0.7),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 작은 로고 버전 (앱바 등에서 사용)
class DrainRewardMiniLogo extends StatelessWidget {
  final double size;

  const DrainRewardMiniLogo({
    Key? key,
    this.size = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green[300]!,
            Colors.green[500]!,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.4),
        boxShadow: [
          BoxShadow(
            color: Colors.green[700]!.withOpacity(0.4),
            blurRadius: 8,
            offset: Offset(2, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 하이라이트
          Positioned(
            top: size * 0.15,
            left: size * 0.15,
            child: Container(
              width: size * 0.3,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          // 중앙 아이콘
          Icon(
            Icons.water_drop,
            size: size * 0.5,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}