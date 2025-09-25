# 드레인 리워드 앱 (Drain Reward App)

하수구가 막혀있는 사진을 찍으면 리워드를 주는 Flutter 앱입니다. 청소를 하고 인증을 한다면 추가 리워드도 받을 수 있습니다.

## 주요 기능

### 📱 핵심 기능
- **하수구 촬영**: 카메라로 막힌 하수구 사진 촬영
- **위치 기반 중복 체크**: GPS를 활용해 같은 장소는 2일마다 한 번만 촬영 가능
- **리워드 시스템**: 기본 10포인트 + 청소 완료시 20포인트 추가 = 최대 30포인트
- **지도 화면**: Google Maps로 촬영 기록 위치 표시
- **기록 관리**: 촬영한 사진과 정보를 데이터베이스에 저장

### 🏆 포인트 시스템
- 하수구 발견: **+10 포인트**
- 하수구 청소 완료: **+30 포인트** (발견 10 + 청소 보너스 20)

### 📍 위치 제한
- 같은 위치 (100m 반경)에서는 2일에 한 번만 촬영 가능
- GPS를 통한 정확한 위치 추적

## 앱 구조

```
lib/
├── main.dart                    # 앱 엔트리 포인트
├── models/
│   └── drain_record.dart       # 하수구 기록 데이터 모델
├── providers/
│   └── app_state.dart          # 앱 상태 관리 (Provider)
├── services/
│   ├── database_service.dart   # SQLite 데이터베이스 서비스
│   └── location_service.dart   # 위치 서비스
└── screens/
    ├── home_screen.dart        # 홈 화면 (메인 대시보드)
    ├── camera_screen.dart      # 카메라 촬영 화면
    ├── map_screen.dart         # 지도 화면
    └── history_screen.dart     # 촬영 기록 화면
```

## 사용된 주요 패키지

### 카메라 및 이미지
- `camera`: 카메라 촬영
- `image_picker`: 이미지 선택
- `path_provider`: 파일 저장 경로

### 위치 서비스
- `geolocator`: GPS 위치 추적
- `permission_handler`: 권한 관리

### 지도
- `flutter_map`: OpenStreetMap 기반 지도
- `latlong2`: 위도/경도 좌표 처리

### 데이터 저장
- `sqflite`: SQLite 데이터베이스
- `path`: 파일 경로 관리

### 상태 관리
- `provider`: 앱 상태 관리

### 기타
- `intl`: 날짜/시간 형식화

## 설치 및 실행

### 필수 준비사항
1. Flutter SDK 3.35.3 이상
2. Android Studio 또는 VS Code
3. Android/iOS 개발 환경 설정

### 지도 설정
- OpenStreetMap을 사용하므로 별도의 API 키가 필요하지 않습니다
- 인터넷 연결만 있으면 지도가 자동으로 로드됩니다

### 실행 방법
```bash
# 패키지 의존성 설치
flutter pub get

# 디버그 모드로 실행
flutter run

# APK 빌드 (Android)
flutter build apk --release
```

## 권한 설정

### Android (AndroidManifest.xml)
- `CAMERA`: 카메라 접근
- `ACCESS_FINE_LOCATION`: 정확한 위치 접근
- `ACCESS_COARSE_LOCATION`: 대략적인 위치 접근
- `WRITE_EXTERNAL_STORAGE`: 파일 저장
- `READ_EXTERNAL_STORAGE`: 파일 읽기
- `INTERNET`: 지도 로드

### iOS (Info.plist)
- `NSCameraUsageDescription`: 카메라 사용 목적
- `NSLocationWhenInUseUsageDescription`: 위치 사용 목적
- `NSPhotoLibraryUsageDescription`: 사진 라이브러리 접근

## 사용법

### 1. 홈 화면
- 총 포인트와 촬영 기록 수 확인
- '하수구 촬영하기' 버튼으로 카메라 화면 이동

### 2. 카메라 촬영
- 하수구 발견 시 카메라로 사진 촬영
- 사진 확인 후 저장 결정
- 청소 완료 여부 선택 (추가 포인트)

### 3. 지도 화면
- 촬영한 위치들을 지도에 표시
- 빨간 마커: 하수구 발견만
- 초록 마커: 청소 완료
- 파란 마커: 현재 위치

### 4. 기록 화면
- 촬영한 모든 기록을 시간순으로 표시
- 사진, 위치, 포인트 정보 확인
- 기록 클릭시 상세 정보 표시

## 데이터베이스 구조

```sql
CREATE TABLE drain_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    imagePath TEXT NOT NULL,
    timestamp TEXT NOT NULL,
    isCleaned INTEGER NOT NULL,
    rewardPoints INTEGER NOT NULL
);
```

## 기술적 특징

### 위치 기반 중복 방지
- Haversine 공식을 사용한 거리 계산
- 100m 반경 내 2일 제한 로직

### 이미지 관리
- 앱 전용 디렉토리에 사진 저장
- 타임스탬프 기반 파일명 생성

### 상태 관리
- Provider 패턴으로 앱 전역 상태 관리
- 데이터베이스와 UI 동기화

## 향후 개선사항
- 서버 연동으로 다중 사용자 지원
- 포인트 교환 시스템
- 소셜 기능 (랭킹, 공유 등)
- AI 기반 하수구 자동 인식

## 라이선스
MIT License
