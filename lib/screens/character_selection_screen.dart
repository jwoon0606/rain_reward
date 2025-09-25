import 'package:flutter/material.dart';
import '../models/user_character.dart';
import '../widgets/character_widget.dart';

class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({Key? key}) : super(key: key);

  @override
  State<CharacterSelectionScreen> createState() => _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  String _selectedType = 'pikmini';
  String _selectedColor = 'yellow';
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticInOut,
    ));

    // 귀여운 바운스 애니메이션 시작
    _bounceController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _nameController.dispose();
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
              Colors.blue[100]!,
              Colors.green[100]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // 제목
                Text(
                  '나만의 환경 지킴이를 만들어보세요!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '🌱 지구를 사랑하는 착한 친구들이에요',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // 선택된 캐릭터 미리보기 (애니메이션)
                AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -_bounceAnimation.value),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CharacterWidget(
                          character: UserCharacter(
                            name: _nameController.text.isEmpty ? '새로운 지킴이' : _nameController.text,
                            characterType: _selectedType,
                            color: _selectedColor,
                          ),
                          size: 150,
                          showStats: false,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // 이름 입력
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: '환경 지킴이의 이름을 지어주세요 🌱',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    onChanged: (value) {
                      setState(() {}); // 미리보기 업데이트
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // 캐릭터 타입 선택
                Text(
                  '성격 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                ),
                const SizedBox(height: 12),
                _buildTypeSelector(),
                const SizedBox(height: 24),

                // 색상 선택
                Text(
                  '색상 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                ),
                const SizedBox(height: 12),
                _buildColorSelector(),

                const Spacer(),

                // 완료 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _nameController.text.isNotEmpty ? _createCharacter : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      '환경 지킴이 만들기! 🌱',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    final types = {
      'pikmini': {'name': '소심이', 'desc': '작고 조용해요'},
      'chubby': {'name': '토실이', 'desc': '통통하고 느려요'},
      'sleepy': {'name': '졸린이', 'desc': '항상 졸려요'},
      'excited': {'name': '신난이', 'desc': '항상 들떠있어요'},
    };

    return Row(
      children: types.entries.map((entry) {
        final isSelected = _selectedType == entry.key;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedType = entry.key;
              });
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4),
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.yellow[200] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected ? Colors.yellow[400]! : Colors.grey[300]!,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    entry.value['name']!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.grey[700] : Colors.grey[500],
                    ),
                  ),
                  Text(
                    entry.value['desc']!,
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected ? Colors.grey[600] : Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildColorSelector() {
    final colors = {
      'yellow': Colors.yellow[300]!,
      'red': Colors.red[300]!,
      'blue': Colors.blue[300]!,
      'green': Colors.green[300]!,
      'purple': Colors.purple[300]!,
      'pink': Colors.pink[300]!,
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: colors.entries.map((entry) {
        final isSelected = _selectedColor == entry.key;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = entry.key;
            });
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: entry.value,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.grey[700]! : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: entry.value.withOpacity(0.4),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _createCharacter() {
    final character = UserCharacter(
      name: _nameController.text,
      characterType: _selectedType,
      color: _selectedColor,
    );

    Navigator.of(context).pop(character);
  }
}