# Drain Reward 앱 아이콘 가이드

## 🎨 앱 아이콘 디자인

### 기본 컨셉
- **3D 녹색 원형 캐릭터**
- **가운데 물방울 아이콘**
- **그라데이션**: 연두색 → 진한 초록색
- **하이라이트**: 좌상단 흰색 스팟
- **그림자**: 우하단 어두운 그림자

### 색상 팔레트
```
Primary Green: #81C784 (Colors.green[300])
Dark Green: #4CAF50 (Colors.green[500])
Shadow: #388E3C (Colors.green[700])
Highlight: #FFFFFF (0.6 opacity)
Water Drop: #42A5F5 (Colors.blue[400])
```

### 사이즈별 아이콘 (픽셀)
- **Android**: 192x192 (xxxhdpi)
- **iOS**: 180x180 (@3x)
- **Web**: 512x512

## 🛠️ 제작 방법

### Option 1: Figma에서 제작
1. 192x192 캔버스 생성
2. 원형 (160x160) 중앙 배치
3. 그라데이션 적용: #81C784 → #4CAF50
4. 하이라이트 타원 (40x25) 좌상단
5. 물방울 아이콘 (48x48) 중앙
6. 그림자 효과 추가

### Option 2: Canva에서 제작
1. "앱 아이콘" 템플릿 선택
2. 원형 배경 추가
3. 색상: 녹색 그라데이션
4. 물방울 아이콘 추가 (흰색)
5. 3D 효과 적용

### Option 3: AI 도구 활용
```
Prompt: "Create a 3D app icon with green gradient circle background, white water drop in center, highlight on top-left, shadow on bottom-right, clean modern design, environmental theme"
```

## 📱 적용 방법

1. 아이콘 이미지를 `assets/icon/` 폴더에 저장
2. pubspec.yaml 설정:
```yaml
flutter_icons:
  android: true
  ios: true
  image_path: "assets/icon/app_icon.png"
  adaptive_icon_background: "#81C784"
  adaptive_icon_foreground: "assets/icon/app_icon_foreground.png"
```

3. 명령어 실행:
```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

## 🎯 핵심 요소
- **친환경적** 녹색 테마
- **3D 입체감** (그라데이션 + 그림자)
- **깔끔한 디자인** (심플하고 명확)
- **브랜드 일관성** (앱 내 로고와 통일감)

## 💡 참고사항
- 배경 투명하게 제작
- 해상도 최소 512x512로 제작 후 다운스케일
- Android는 적응형 아이콘 고려
- iOS는 둥근 모서리 자동 적용됨