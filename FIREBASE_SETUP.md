# Firebase 설정 가이드

## 1. Firebase 프로젝트 생성

1. [Firebase Console](https://console.firebase.google.com/) 접속
2. "프로젝트 추가" 클릭
3. 프로젝트 이름 입력 (예: bizblah)
4. Google Analytics 설정 (선택사항)

## 2. Android 앱 추가

1. Firebase Console에서 Android 아이콘 클릭
2. 패키지 이름 입력: `com.bizblah.bizblah`
3. `google-services.json` 다운로드
4. `android/app/` 디렉토리에 파일 복사

### Android 설정 파일 수정

#### `android/build.gradle` (프로젝트 레벨)

```gradle
buildscript {
    dependencies {
        // ... 기존 dependencies
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

#### `android/app/build.gradle`

```gradle
apply plugin: 'com.android.application'
apply plugin: 'kotlin-android'
apply plugin: 'com.google.gms.google-services'  // 추가

// ...
dependencies {
    // ... 기존 dependencies
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-analytics'
}
```

## 3. iOS 앱 추가

1. Firebase Console에서 iOS 아이콘 클릭
2. 번들 ID 입력: `com.bizblah.bizblah`
3. `GoogleService-Info.plist` 다운로드
4. Xcode에서 `ios/Runner/` 디렉토리에 파일 추가

### iOS 설정

1. Xcode에서 `ios/Runner.xcworkspace` 열기
2. `Runner` 타겟 선택
3. "Signing & Capabilities"에서 번들 ID 확인
4. `GoogleService-Info.plist`가 프로젝트에 포함되어 있는지 확인

## 4. Firebase 서비스 활성화

### Authentication

1. Firebase Console > Authentication
2. "시작하기" 클릭
3. "Sign-in method" 탭
4. "전화번호" 활성화
5. 테스트 전화번호 추가 (개발용)

### Firestore Database

1. Firebase Console > Firestore Database
2. "데이터베이스 만들기" 클릭
3. "테스트 모드에서 시작" 선택 (개발 중)
4. 위치 선택 (예: asia-northeast3)

### Storage

1. Firebase Console > Storage
2. "시작하기" 클릭
3. 보안 규칙 설정 (테스트 모드)
4. 위치 선택 (Firestore와 동일 권장)

### Cloud Functions (선택사항)

1. Firebase Console > Functions
2. "시작하기" 클릭
3. Node.js 환경 설정

## 5. Flutter Firebase 플러그인 설정

### `lib/main.dart` 수정

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';  // flutterfire_cli로 생성

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

### Firebase CLI 설치 및 설정

```bash
# Firebase CLI 설치
npm install -g firebase-tools

# FlutterFire CLI 설치
dart pub global activate flutterfire_cli

# Firebase 로그인
firebase login

# FlutterFire 설정
flutterfire configure
```

`flutterfire configure` 실행 시:
- Firebase 프로젝트 선택
- 플랫폼 선택 (Android, iOS)
- `firebase_options.dart` 파일 자동 생성

## 6. Firestore 보안 규칙

Firebase Console > Firestore Database > 규칙 탭에서 다음 규칙 설정:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Brands
    match /brands/{brandId} {
      allow read: if request.auth != null;
      allow write: if false; // 서버에서만 수정 (Cloud Functions 사용)
    }
    
    // Posts
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (resource.data.authorId == request.auth.uid || 
         request.resource.data.diff(resource.data).affectedKeys().hasOnly(['likeCount', 'likedBy', 'viewCount']));
      allow delete: if request.auth != null && 
        resource.data.authorId == request.auth.uid;
    }
    
    // Comments
    match /comments/{commentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.authorId == request.auth.uid;
    }
    
    // Brand Reviews
    match /brandReviews/{reviewId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if false; // 리뷰는 수정/삭제 불가
    }
  }
}
```

## 7. Storage 보안 규칙

Firebase Console > Storage > 규칙 탭에서 다음 규칙 설정:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /posts/{postId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.resource.size < 10 * 1024 * 1024; // 10MB 제한
    }
  }
}
```

## 8. 테스트

### Android

```bash
flutter run
```

### iOS

```bash
flutter run
```

또는 Xcode에서 직접 실행

## 9. 프로덕션 배포 전 체크리스트

- [ ] Firestore 보안 규칙 프로덕션 모드로 변경
- [ ] Storage 보안 규칙 프로덕션 모드로 변경
- [ ] Authentication 테스트 전화번호 제거
- [ ] API 키 보안 확인
- [ ] Firebase 프로젝트 백업 설정
- [ ] 모니터링 및 알림 설정

## 문제 해결

### Android 빌드 오류

- `google-services.json` 파일 위치 확인
- Gradle 동기화 재실행
- `android/app/build.gradle`에 플러그인 적용 확인

### iOS 빌드 오류

- `GoogleService-Info.plist` 파일이 Xcode 프로젝트에 포함되어 있는지 확인
- CocoaPods 설치 및 업데이트: `cd ios && pod install`
- 번들 ID 일치 확인

### Firebase 초기화 오류

- `firebase_options.dart` 파일 생성 확인
- Firebase 프로젝트 설정 확인
- 네트워크 연결 확인
