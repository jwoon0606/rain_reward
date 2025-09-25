import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

// 이 스크립트는 앱 아이콘용 이미지를 생성합니다
// 실행 방법: dart run generate_app_icon.dart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🎨 Drain Reward 앱 아이콘 생성 중...');

  // 앱 아이콘 위젯 생성
  final Widget iconWidget = AppIconWidget();

  // 이미지로 변환
  final Uint8List? imageBytes = await _widgetToImage(iconWidget, Size(512, 512));

  if (imageBytes != null) {
    // 파일 저장
    final File file = File('app_icon.png');
    await file.writeAsBytes(imageBytes);
    print('✅ 앱 아이콘이 app_icon.png로 저장되었습니다!');
    print('📁 경로: ${file.absolute.path}');
  } else {
    print('❌ 아이콘 생성 실패');
  }
}

class AppIconWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 512,
      height: 512,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF81C784), // Colors.green[300]
            Color(0xFF4CAF50), // Colors.green[500]
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0xFF388E3C).withOpacity(0.4), // Colors.green[700]
            blurRadius: 20,
            offset: Offset(8, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 하이라이트 (3D 효과)
          Positioned(
            top: 80,
            left: 80,
            child: Container(
              width: 120,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),

          // 중앙 물방울 아이콘
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Color(0xFF42A5F5), // Colors.blue[400]
                  Color(0xFF1976D2), // Colors.blue[700]
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.4),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.water_drop,
              size: 120,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

Future<Uint8List?> _widgetToImage(Widget widget, Size size) async {
  try {
    final RenderRepaintBoundary repaintBoundary = RenderRepaintBoundary();

    final RenderView renderView = RenderView(
      child: RenderPositionedBox(
        alignment: Alignment.center,
        child: repaintBoundary,
      ),
      configuration: ViewConfiguration(
        size: size,
        devicePixelRatio: 1.0,
      ),
      view: WidgetsBinding.instance.platformDispatcher.views.first,
    );

    final PipelineOwner pipelineOwner = PipelineOwner();
    final BuildOwner buildOwner = BuildOwner();

    final RenderObjectToWidgetElement<RenderBox> rootElement =
      RenderObjectToWidgetAdapter<RenderBox>(
        container: repaintBoundary,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: size.width,
              height: size.height,
              child: Center(child: widget),
            ),
          ),
        ),
      ).attachToRenderTree(buildOwner);

    buildOwner.buildScope(rootElement);
    buildOwner.finalizeTree();

    pipelineOwner.rootNode = renderView;
    renderView.prepareInitialFrame();

    repaintBoundary.layout(BoxConstraints.tight(size));

    final ui.Image image = await repaintBoundary.toImage(pixelRatio: 1.0);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  } catch (e) {
    print('Error: $e');
    return null;
  }
}