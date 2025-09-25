import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class WidgetToImageConverter {
  // 더 간단한 방법: RepaintBoundary 사용
  static final GlobalKey repaintBoundaryKey = GlobalKey();

  static Widget wrapWithRepaintBoundary(Widget widget) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.all(20),
        child: widget,
      ),
    );
  }

  static Future<Uint8List?> captureWidgetAsImage() async {
    try {
      RenderRepaintBoundary boundary = repaintBoundaryKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print('Error capturing image: $e');
      return null;
    }
  }

  static Future<String?> saveWidgetAsImage({
    String filename = 'drain_reward_logo',
  }) async {
    try {
      final Uint8List? bytes = await captureWidgetAsImage();

      if (bytes == null) return null;

      // 파일 저장 경로 가져오기
      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = '${directory.path}/$filename.png';
      final File file = File(path);

      // 파일 저장
      await file.writeAsBytes(bytes);
      print('Logo saved to: $path');

      return path;
    } catch (e) {
      print('Error saving image: $e');
      return null;
    }
  }
}