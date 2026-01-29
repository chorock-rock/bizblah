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

### Android 설정 파일 수정 -> 여기부터 안드 아직 안함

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

## 4. Web 앱 추가

1. Firebase Console에서 Web 아이콘 (`</>`) 클릭
2. 앱 닉네임 입력 (예: bizblah-web)
3. "Firebase Hosting 설정"은 선택사항 (나중에 설정 가능)
4. **Firebase SDK 추가** 섹션에서 설정 정보 확인
5. `firebaseConfig` 객체의 값들을 복사해두기

### Web 설정 파일 생성

#### `web/index.html` 수정

`web/index.html` 파일을 열고 `<head>` 섹션에 Firebase SDK 스크립트를 추가합니다:

```html
<!DOCTYPE html>
<html>
<head>
  <base href="$FLUTTER_BASE_HREF">

  <meta charset="UTF-8">
  <meta content="IE=Edge" http-equiv="X-UA-Compatible">
  <meta name="description" content="BIZBLAH - 프랜차이즈 점주 익명 커뮤니티">

  <!-- iOS meta tags & icons -->
  <meta name="mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="black">
  <meta name="apple-mobile-web-app-title" content="BIZBLAH">
  <link rel="apple-touch-icon" href="icons/Icon-192.png">

  <!-- Favicon -->
  <link rel="icon" type="image/png" href="favicon.png"/>

  <title>BIZBLAH</title>
  <link rel="manifest" href="manifest.json">

  <!-- Firebase SDK 추가 (compat 버전 사용) -->
  <script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js"></script>
  <script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-auth-compat.js"></script>
  <script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-firestore-compat.js"></script>
  <script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-storage-compat.js"></script>
  
  <!-- Firebase 설정 -->
  <script>
    // flutterfire configure 실행 후 생성된 firebase_options.dart에서 값 복사
    // 또는 Firebase Console > 프로젝트 설정 > 일반 > 내 앱 > 웹 앱에서 복사
    const firebaseConfig = {
      apiKey: "YOUR_API_KEY",
      authDomain: "YOUR_PROJECT_ID.firebaseapp.com",
      projectId: "YOUR_PROJECT_ID",
      storageBucket: "YOUR_PROJECT_ID.appspot.com",
      messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
      appId: "YOUR_APP_ID",
      measurementId: "YOUR_MEASUREMENT_ID" // Analytics 사용 시
    };
    
    // Firebase 초기화
    firebase.initializeApp(firebaseConfig);
  </script>
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
```

**설정 값 찾는 방법**:

1. **flutterfire configure 사용 (권장)**:
   ```bash
   flutterfire configure
   ```
   실행 후 `lib/firebase_options.dart` 파일에서 웹 설정 값 확인:
   ```dart
   static const FirebaseOptions web = FirebaseOptions(
     apiKey: 'YOUR_API_KEY',
     appId: 'YOUR_APP_ID',
     messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
     projectId: 'YOUR_PROJECT_ID',
     authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
     storageBucket: 'YOUR_PROJECT_ID.appspot.com',
   );
   ```

2. **Firebase Console에서 직접 복사**:
   - Firebase Console > 프로젝트 설정 > 일반
   - "내 앱" 섹션에서 웹 앱 선택
   - "Firebase SDK 추가" 섹션의 설정 값 복사

#### `web/manifest.json` 확인

웹 앱의 메타데이터가 올바르게 설정되어 있는지 확인:

```json
{
  "name": "BIZBLAH",
  "short_name": "BIZBLAH",
  "start_url": ".",
  "display": "standalone",
  "background_color": "#0175C2",
  "theme_color": "#0175C2",
  "description": "프랜차이즈 점주 익명 커뮤니티",
  "orientation": "portrait-primary",
  "prefer_related_applications": false,
  "icons": [
    {
      "src": "icons/Icon-192.png",
      "sizes": "192x192",
      "type": "image/png"
    },
    {
      "src": "icons/Icon-512.png",
      "sizes": "512x512",
      "type": "image/png"
    }
  ]
}
```

### Web 인증 도메인 설정

1. Firebase Console > Authentication > Settings
2. "승인된 도메인" 섹션 확인
3. 로컬 개발용으로 `localhost`가 자동으로 추가되어 있음
4. 프로덕션 도메인 추가 필요 시 "도메인 추가" 클릭

### Web CORS 설정 (Storage 사용 시)

Firebase Storage를 웹에서 사용하려면 CORS 설정이 필요할 수 있습니다:

1. Firebase Console > Storage > Settings
2. CORS 설정 확인
3. 필요 시 `gsutil`을 사용하여 CORS 설정:

```bash
# gsutil 설치 (Google Cloud SDK 필요)
gsutil cors set cors.json gs://YOUR_PROJECT_ID.appspot.com
```

`cors.json` 파일 내용:
```json
[
  {
    "origin": ["*"],
    "method": ["GET", "POST", "PUT", "DELETE", "HEAD"],
    "maxAgeSeconds": 3600
  }
]
```

## 5. Firebase 서비스 활성화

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

## 6. Flutter Firebase 플러그인 설정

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

#### 1단계: Node.js 설치 확인

FlutterFire CLI는 Node.js가 필요합니다. 먼저 Node.js가 설치되어 있는지 확인:

```bash
node --version
npm --version
```

설치되어 있지 않다면 [Node.js 공식 사이트](https://nodejs.org/)에서 다운로드하여 설치하세요.

#### 2단계: Firebase CLI 설치

```bash
# Firebase CLI 설치
npm install -g firebase-tools

# 설치 확인
firebase --version
```

#### 3단계: FlutterFire CLI 설치

```bash
# FlutterFire CLI 설치
dart pub global activate flutterfire_cli

# 설치 확인
flutterfire --version
```

**만약 `flutterfire: command not found` 오류가 발생한다면:**

**Windows (PowerShell)**:
```powershell
# PATH에 pub cache bin 추가 확인
$env:PATH += ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin"

# 또는 영구적으로 추가하려면:
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin", "User")
```

**Windows (CMD)**:
```cmd
set PATH=%PATH%;%USERPROFILE%\AppData\Local\Pub\Cache\bin
```

**macOS/Linux**:
```bash
# PATH에 pub cache bin 추가
export PATH="$PATH":"$HOME/.pub-cache/bin"

# 영구적으로 추가하려면 ~/.bashrc 또는 ~/.zshrc에 추가:
echo 'export PATH="$PATH":"$HOME/.pub-cache/bin"' >> ~/.bashrc
source ~/.bashrc
```

**대안: 전체 경로로 실행**

```bash
# Windows
dart pub global run flutterfire_cli:flutterfire configure

# macOS/Linux
~/.pub-cache/bin/flutterfire configure
```

#### 4단계: Firebase 로그인

```bash
# Firebase 로그인
firebase login

# 또는 브라우저 없이 로그인 (CI/CD 환경)
firebase login --no-localhost
```

#### 5단계: FlutterFire 설정

```bash
# FlutterFire 설정 실행
flutterfire configure

# 또는 전체 경로로 실행
dart pub global run flutterfire_cli:flutterfire configure
```

`flutterfire configure` 실행 시:
- Firebase 프로젝트 선택
- 플랫폼 선택 (Android, iOS, **Web**)
- `firebase_options.dart` 파일 자동 생성

**설정 파일 위치**: `lib/firebase_options.dart`

**웹 플랫폼 선택 시**:
- `firebase_options.dart`에 웹용 설정이 자동으로 포함됨
- `web/index.html`에 Firebase SDK 스크립트를 수동으로 추가해야 함 (위의 웹 설정 참고)

## 7. Firestore 보안 규칙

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

## 8. Storage 보안 규칙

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

## 9. 테스트

### Android

```bash
flutter run -d android
```

또는 특정 디바이스:
```bash
flutter devices  # 사용 가능한 디바이스 확인
flutter run -d <device-id>
```

### iOS

```bash
flutter run -d ios
```

또는 Xcode에서 직접 실행

### Web

```bash
# 웹 서버 실행
flutter run -d chrome

# 또는 특정 브라우저
flutter run -d edge
flutter run -d firefox
```

**웹 개발 서버 옵션**:
```bash
# 특정 포트로 실행
flutter run -d chrome --web-port=8080

# 릴리스 모드로 빌드
flutter build web
# 빌드된 파일은 build/web/ 디렉토리에 생성됨
```

**웹 테스트 시 주의사항**:
- 휴대폰 인증은 웹에서 제한적으로 작동할 수 있음
- Firebase Console에서 테스트 전화번호를 추가해야 할 수 있음
- HTTPS가 필요할 수 있음 (로컬 개발은 `localhost`에서 HTTP 허용)

## 10. 프로덕션 배포 전 체크리스트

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

### flutterfire 명령어를 찾을 수 없는 경우

**오류**: `bash: flutterfire: command not found` 또는 `flutterfire: command not found`

**해결 방법**:

1. **FlutterFire CLI 재설치**:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **PATH 확인**:
   ```bash
   # Windows
   echo %USERPROFILE%\AppData\Local\Pub\Cache\bin
   
   # macOS/Linux
   echo $HOME/.pub-cache/bin
   ```

3. **전체 경로로 실행**:
   ```bash
   # Windows
   %USERPROFILE%\AppData\Local\Pub\Cache\bin\flutterfire configure
   
   # macOS/Linux
   ~/.pub-cache/bin/flutterfire configure
   ```

4. **또는 pub global run 사용**:
   ```bash
   dart pub global run flutterfire_cli:flutterfire configure
   ```

5. **수동 설정 (대안)**:
   - Firebase Console에서 각 플랫폼의 설정 파일 다운로드
   - `firebase_options.dart` 파일을 수동으로 생성
   - 예시는 아래 참고

### Web 빌드 오류

- `web/index.html`에 Firebase SDK 스크립트가 추가되어 있는지 확인
- `firebaseConfig` 값이 올바른지 확인
- 브라우저 콘솔에서 오류 메시지 확인
- CORS 설정 확인 (Storage 사용 시)

### Web 인증 오류

- Firebase Console > Authentication > Settings에서 도메인이 승인되었는지 확인
- `localhost`는 자동으로 승인되지만, 다른 도메인은 수동 추가 필요
- 휴대폰 인증은 웹에서 제한적이므로 테스트 전화번호 사용 권장

## 11. 수동 설정 방법 (flutterfire CLI 사용 불가 시)

FlutterFire CLI를 사용할 수 없는 경우, 수동으로 `firebase_options.dart` 파일을 생성할 수 있습니다.

### `lib/firebase_options.dart` 파일 생성

```dart
// File was generated by FlutterFire CLI.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.bizblah.bizblah',
  );
}
```

### 설정 값 찾는 방법

1. **Firebase Console 접속**:
   - [Firebase Console](https://console.firebase.google.com/) 접속
   - 프로젝트 선택

2. **웹 앱 설정 값**:
   - 프로젝트 설정 > 일반 > 내 앱 > 웹 앱
   - "Firebase SDK 추가" 섹션의 설정 값 복사

3. **Android 설정 값**:
   - `android/app/google-services.json` 파일에서 확인
   - 또는 프로젝트 설정 > 일반 > 내 앱 > Android 앱

4. **iOS 설정 값**:
   - `ios/Runner/GoogleService-Info.plist` 파일에서 확인
   - 또는 프로젝트 설정 > 일반 > 내 앱 > iOS 앱

### main.dart 수정

수동으로 생성한 `firebase_options.dart`를 사용하려면 `lib/main.dart`를 수정:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';  // 수동 생성한 파일

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase 초기화 실패: $e');
  }
  
  runApp(const MyApp());
}
```
