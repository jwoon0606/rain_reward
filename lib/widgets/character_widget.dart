import 'package:flutter/material.dart';
import '../models/user_character.dart';

class CharacterWidget extends StatelessWidget {
  final UserCharacter character;
  final double size;
  final bool showStats;
  final bool isAnimated;

  const CharacterWidget({
    Key? key,
    required this.character,
    this.size = 120,
    this.showStats = false,
    this.isAnimated = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 그림자
              Positioned(
                bottom: 5,
                child: Container(
                  width: size * 0.6,
                  height: size * 0.1,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              // 캐릭터 몸체
              AnimatedContainer(
                duration: isAnimated ? Duration(milliseconds: 500) : Duration.zero,
                width: size * 0.8,
                height: size * 0.8,
                decoration: BoxDecoration(
                  color: _getCharacterColor(),
                  borderRadius: BorderRadius.circular(size * 0.4),
                  boxShadow: [
                    BoxShadow(
                      color: _getCharacterColor().withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // 얼굴
                    Positioned(
                      top: size * 0.15,
                      left: size * 0.1,
                      right: size * 0.1,
                      child: _buildFace(),
                    ),
                    // 다리들 (하찮은 포인트!)
                    Positioned(
                      bottom: -5,
                      left: size * 0.2,
                      child: _buildLeg(),
                    ),
                    Positioned(
                      bottom: -5,
                      right: size * 0.2,
                      child: _buildLeg(),
                    ),
                    // 캐릭터 타입별 특징
                    if (character.characterType == 'sleepy')
                      Positioned(
                        top: size * 0.1,
                        right: size * 0.1,
                        child: _buildSleepBubble(),
                      ),
                    if (character.characterType == 'excited')
                      ..._buildExcitementStars(),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showStats) ...[
          const SizedBox(height: 8),
          Text(
            character.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          Text(
            'Lv.${character.level}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          if (character.level < 10)
            Container(
              width: size * 0.8,
              height: 4,
              margin: EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: character.levelProgress,
                child: Container(
                  decoration: BoxDecoration(
                    color: _getCharacterColor(),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildFace() {
    switch (character.characterType) {
      case 'sleepy':
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(width: 6, height: 2, color: Colors.black54), // 감은 눈
            Container(width: 6, height: 2, color: Colors.black54),
          ],
        );
      case 'excited':
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        );
      case 'chubby':
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(3))),
                Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(3))),
              ],
            ),
            SizedBox(height: 8),
            Container(
              width: 12,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        );
      default: // 'pikmini'
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(width: 4, height: 4, decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(2))),
            Container(width: 4, height: 4, decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(2))),
          ],
        );
    }
  }

  Widget _buildLeg() {
    return Container(
      width: 6,
      height: 12,
      decoration: BoxDecoration(
        color: _getCharacterColor().withOpacity(0.8),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildSleepBubble() {
    return Container(
      width: 20,
      height: 15,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text('z',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ),
    );
  }

  List<Widget> _buildExcitementStars() {
    return [
      Positioned(
        top: 5,
        left: 10,
        child: Icon(Icons.star, color: Colors.yellow[600], size: 12),
      ),
      Positioned(
        top: 10,
        right: 8,
        child: Icon(Icons.star, color: Colors.yellow[600], size: 8),
      ),
    ];
  }

  Color _getCharacterColor() {
    switch (character.color) {
      case 'red':
        return Colors.red[300]!;
      case 'blue':
        return Colors.blue[300]!;
      case 'green':
        return Colors.green[300]!;
      case 'purple':
        return Colors.purple[300]!;
      case 'pink':
        return Colors.pink[300]!;
      default:
        return Colors.yellow[300]!;
    }
  }
}

// 캐릭터 선택 그리드
class CharacterSelectionGrid extends StatelessWidget {
  final Function(String type, String color) onCharacterSelected;

  const CharacterSelectionGrid({
    Key? key,
    required this.onCharacterSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final types = ['pikmini', 'chubby', 'sleepy', 'excited'];
    final colors = ['yellow', 'red', 'blue', 'green', 'purple', 'pink'];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 12, // 4 types × 3 colors (random selection)
      itemBuilder: (context, index) {
        final type = types[index % types.length];
        final color = colors[index % colors.length];

        final character = UserCharacter(
          name: '',
          characterType: type,
          color: color,
        );

        return GestureDetector(
          onTap: () => onCharacterSelected(type, color),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: CharacterWidget(
              character: character,
              size: 80,
              isAnimated: false,
            ),
          ),
        );
      },
    );
  }
}