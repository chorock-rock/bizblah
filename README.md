# 📄 BIZBLAH (비즈블라)

**프랜차이즈 점주 익명 커뮤니티**

## 프로젝트 개요

BIZBLAH는 프랜차이즈 가맹점주들을 위한 브랜드별 익명 커뮤니티 앱입니다. 점주들이 익명으로 솔직한 정보를 공유할 수 있는 플랫폼을 제공합니다.

## 기술 스택

- **프론트엔드**: Flutter (iOS/Android)
- **백엔드**: Firebase
  - Authentication (Phone)
  - Firestore
  - Storage
  - Functions
- **상태 관리**: Provider
- **라우팅**: GoRouter

## 주요 기능

1. **사업자 인증**: 사업자등록번호 기반 인증
2. **본인 인증**: 휴대폰 본인 인증
3. **브랜드 매칭**: 사업자명 기반 자동 브랜드 매칭
4. **브랜드 리뷰**: 카테고리별 별점 평가 (필수) + 텍스트 리뷰 (선택)
5. **게시판 시스템**:
   - 전체 게시판 (모든 점주)
   - 브랜드 게시판 (해당 브랜드 점주만, 7명 이상 활성화)
6. **익명 게시글**: 이미지/영상 업로드 지원
7. **마이페이지**: 내가 쓴 글, 댓글, 리뷰 관리

## 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── models/                   # 데이터 모델
│   ├── user_model.dart
│   ├── brand_model.dart
│   ├── post_model.dart
│   ├── comment_model.dart
│   └── brand_review_model.dart
├── screens/                  # 화면
│   ├── splash_screen.dart
│   ├── business_auth_screen.dart
│   ├── phone_auth_screen.dart
│   ├── brand_review_screen.dart
│   ├── home_screen.dart
│   ├── board_screen.dart
│   ├── create_post_screen.dart
│   ├── post_detail_screen.dart
│   └── mypage_screen.dart
├── services/                 # 서비스 레이어
│   ├── auth_service.dart
│   ├── brand_service.dart
│   ├── post_service.dart
│   ├── review_service.dart
│   └── business_api_service.dart
├── providers/                # 상태 관리
│   └── user_provider.dart
└── constants/               # 상수
    └── app_constants.dart
```

## 설치 및 실행

### 1. Flutter 설치 확인

```bash
flutter doctor
```

### 2. 의존성 설치

```bash
flutter pub get
```

### 3. Firebase 설정

#### Android 설정

1. Firebase Console에서 Android 앱 추가
2. `google-services.json` 파일을 `android/app/` 디렉토리에 복사
3. `android/build.gradle`에 다음 추가:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
4. `android/app/build.gradle`에 다음 추가:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

#### iOS 설정

1. Firebase Console에서 iOS 앱 추가
2. `GoogleService-Info.plist` 파일을 `ios/Runner/` 디렉토리에 복사
3. Xcode에서 프로젝트 열기 및 설정

### 4. Firebase 프로젝트 설정

Firebase Console에서 다음을 활성화:

- **Authentication**: Phone 인증 활성화
- **Firestore Database**: 데이터베이스 생성 (테스트 모드)
- **Storage**: 스토리지 활성화
- **Functions**: 필요시 Cloud Functions 배포

### 5. Firestore 보안 규칙 설정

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
      allow write: if false; // 서버에서만 수정
    }
    
    // Posts
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.authorId == request.auth.uid;
    }
    
    // Brand Reviews
    match /brandReviews/{reviewId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if false; // 리뷰는 수정 불가
    }
  }
}
```

### 6. 앱 실행

```bash
flutter run
```

## 환경 변수 및 설정

### 사업자 조회 API

`lib/services/business_api_service.dart`에서 실제 사업자 조회 API를 연동해야 합니다.

현재는 모의 데이터를 반환하도록 되어 있습니다. 실제 API로 교체 필요:

```dart
// TODO: 실제 API 엔드포인트로 교체 필요
final response = await http.get(
  Uri.parse('https://api.example.com/business/verify?number=$registrationNumber'),
);
```

### 브랜드 키워드 설정

`lib/constants/app_constants.dart`에서 브랜드 매칭 키워드를 추가/수정할 수 있습니다:

```dart
static const Map<String, List<String>> brandKeywords = {
  'CU': ['CU', '씨유', '씨유편의점'],
  'GS25': ['GS25', '지에스25', 'GS25편의점'],
  // 추가 브랜드...
};
```

## 주요 데이터 구조

### User Collection

```dart
{
  uid: string,
  phoneNumber: string,
  businessRegistrationNumber: string,
  businessName: string,
  businessType: string,
  brandId: string,
  brandName: string,
  hasWrittenReview: boolean,
  createdAt: timestamp,
  lastLoginAt: timestamp
}
```

### Brand Collection

```dart
{
  id: string,
  name: string,
  logoUrl: string?,
  memberCount: number,
  isActive: boolean,
  averageRatings: {
    "본사 지원 만족도": number,
    "수익성 만족도": number,
    ...
  },
  createdAt: timestamp
}
```

### Post Collection

```dart
{
  id: string,
  authorId: string,
  brandId: string?,
  scope: "all" | "brand",
  content: string,
  imageUrls: string[],
  videoUrls: string[],
  viewCount: number,
  likeCount: number,
  likedBy: string[],
  createdAt: timestamp,
  updatedAt: timestamp
}
```

## 개발 TODO

- [ ] 댓글 기능 구현
- [ ] 푸시 알림 설정
- [ ] 이미지/영상 업로드 최적화
- [ ] 검색 기능
- [ ] 신고 기능
- [ ] 관리자 기능
- [ ] 통계 대시보드

## 라이선스

이 프로젝트는 비즈블라의 소유입니다.
