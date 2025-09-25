import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../utils/widget_to_image.dart';

class LogoExportScreen extends StatefulWidget {
  const LogoExportScreen({Key? key}) : super(key: key);

  @override
  State<LogoExportScreen> createState() => _LogoExportScreenState();
}

class _LogoExportScreenState extends State<LogoExportScreen> {
  String? _savedPath;
  Widget? _currentWidget;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('로고 내보내기'),
        backgroundColor: Colors.blue,
      ),
      body: Container(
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
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // 현재 캡처할 로고
                if (_currentWidget != null)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '저장할 로고 미리보기',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 20),
                        WidgetToImageConverter.wrapWithRepaintBoundary(_currentWidget!),
                        SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _saveCurrentWidget,
                          icon: Icon(Icons.download),
                          label: Text('이미지로 저장'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[500],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  // 로고 선택 버튼들
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(
                            '저장할 로고를 선택하세요',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 30),

                          _buildLogoOption(
                            title: '메인 로고 (정적)',
                            widget: DrainRewardLogo(
                              size: 150,
                              animated: false,
                              showText: true,
                            ),
                          ),
                          SizedBox(height: 20),

                          _buildLogoOption(
                            title: '로고만 (텍스트 없음)',
                            widget: DrainRewardLogo(
                              size: 150,
                              animated: false,
                              showText: false,
                            ),
                          ),
                          SizedBox(height: 20),

                          _buildLogoOption(
                            title: '미니 로고',
                            widget: DrainRewardMiniLogo(size: 100),
                          ),
                        ],
                      ),
                    ),
                  ),

                // 상태 표시
                if (_savedPath != null)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[600], size: 32),
                        SizedBox(height: 8),
                        Text(
                          '✅ 저장 완료!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '앱 문서 폴더에 저장되었습니다',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: _savedPath!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('경로가 클립보드에 복사되었습니다')),
                                );
                              },
                              icon: Icon(Icons.copy, size: 16),
                              label: Text('경로 복사'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green[500],
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _currentWidget = null;
                                  _savedPath = null;
                                });
                              },
                              icon: Icon(Icons.add, size: 16),
                              label: Text('다른 로고'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[500],
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoOption({
    required String title,
    required Widget widget,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentWidget = widget;
          _savedPath = null;
        });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 120,
              child: FittedBox(
                fit: BoxFit.contain,
                child: widget,
              ),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app, size: 16, color: Colors.blue[600]),
                SizedBox(width: 4),
                Text(
                  '탭하여 선택',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCurrentWidget() async {
    if (_currentWidget == null) return;

    try {
      // 잠깐 대기 후 캡처 (렌더링 완료를 위해)
      await Future.delayed(Duration(milliseconds: 100));

      final String? path = await WidgetToImageConverter.saveWidgetAsImage(
        filename: 'drain_reward_logo_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (path != null) {
        setState(() {
          _savedPath = path;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ 로고 저장 완료!'),
            backgroundColor: Colors.green[600],
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ 저장 실패'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ 오류 발생: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }
}