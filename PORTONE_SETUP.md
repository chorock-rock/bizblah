# 포트원(PortOne) 본인인증 설정 가이드

포트원(구 아임포트)을 사용한 휴대폰 본인인증 기능 설정 가이드입니다.

## 목차

1. [포트원 가입 및 가맹점 코드 발급](#1-포트원-가입-및-가맹점-코드-발급)
2. [Flutter 패키지 설치](#2-flutter-패키지-설치)
3. [iOS 설정](#3-ios-설정)
4. [Android 설정](#4-android-설정)
5. [코드 구현](#5-코드-구현)
6. [테스트](#6-테스트)
7. [문제 해결](#7-문제-해결)

---

## 1. 포트원 가입 및 가맹점 코드 발급

### 1.1 포트원 가입

1. [포트원 대시보드](https://admin.portone.io/) 접속
2. 회원가입 또는 로그인
3. 가맹점 등록
 
### 1.2 본인인증 서비스 신청

1. 포트원 대시보드 > **서비스 관리** > **본인인증**
2. 본인인증 서비스 신청
3. PG사 선택 (다날 또는 이니시스 통합인증)
4. 가맹점 코드 발급 확인

### 1.3 가맹점 코드 확인

포트원 대시보드 > **시스템 설정** > **내정보**에서 가맹점 코드 확인

- 테스트 환경: `imp00000000` (기본값)
- 운영 환경: 발급받은 실제 가맹점 코드 사용

---

## 2. Flutter 패키지 설치

### 2.1 pubspec.yaml에 패키지 추가

`pubspec.yaml` 파일의 `dependencies` 섹션에 추가:

```yaml
dependencies:
  # PortOne (본인인증)
  portone_flutter: ^0.12.1
```

### 2.2 패키지 설치

```bash
flutter pub get
```

---

## 3. iOS 설정

iOS에서 포트원 본인인증을 사용하려면 `ios/Runner/Info.plist` 파일에 다음 설정이 필요합니다.

### 3.1 App Scheme 등록

외부 결제 앱에서 결제 후 돌아올 때 사용할 URL identifier를 설정합니다.

1. Xcode에서 `ios/Runner.xcworkspace` 파일 열기
2. 왼쪽 프로젝트 패널 > Runner > Info.plist 파일 클릭
3. `URL types` 속성 추가
4. `item 0`를 확장하여 `URL schemes` 속성 추가
5. `item 0`에 App URL Scheme 값 입력 (예: `bizblah`)

**Info.plist 코드 예시:**

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>bizblah</string>
        </array>
    </dict>
</array>
```

### 3.2 외부 앱 리스트 등록

3rd party 앱(카드사 앱, 간편결제 앱 등)을 실행할 수 있도록 외부 앱 리스트를 등록합니다.

`LSApplicationQueriesSchemes` 속성을 추가하고 외부 앱 URL Scheme 값을 추가합니다.

**Info.plist 코드 예시:**

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <!-- 계좌이체 -->
    <string>kftc-bankpay</string>
    <!-- ISP모바일 -->
    <string>ispmobile</string>
    <!-- 앱스토어 -->
    <string>itms-apps</string>
    <!-- 현대카드-앱카드 -->
    <string>hdcardappcardansimclick</string>
    <!-- 현대카드-공인인증서 -->
    <string>smhyundaiansimclick</string>
    <!-- 신한카드-앱카드 -->
    <string>shinhan-sr-ansimclick</string>
    <!-- 신한카드-공인인증서 -->
    <string>smshinhanansimclick</string>
    <!-- 국민카드-앱카드 -->
    <string>kb-acp</string>
    <!-- 삼성카드-앱카드 -->
    <string>mpocket.online.ansimclick</string>
    <!-- 삼성카드-온라인결제 -->
    <string>ansimclickscard</string>
    <!-- 롯데카드-모바일결제 -->
    <string>lottesmartpay</string>
    <!-- 롯데카드-앱카드 -->
    <string>lotteappcard</string>
    <!-- 하나카드-앱카드 -->
    <string>cloudpay</string>
    <!-- 농협카드-앱카드 -->
    <string>nhappcardansimclick</string>
    <!-- 농협카드-공인인증서 -->
    <string>nonghyupcardansimclick</string>
    <!-- 씨티카드-앱카드 -->
    <string>citispay</string>
    <!-- 씨티카드-공인인증서 -->
    <string>citicardappkr</string>
    <!-- 카카오톡 -->
    <string>kakaotalk</string>
    <!-- 페이코 -->
    <string>payco</string>
    <!-- 토스 -->
    <string>supertoss</string>
    <!-- 네이버페이앱로그인 -->
    <string>naversearchthirdlogin</string>
</array>
```

### 3.3 App Transport Security 설정

웹뷰를 사용하기 위해 App Transport Security 설정이 필요합니다.

1. `App Transport Security Settings` 속성에 `Allow Arbitrary Loads in Web Content` 속성 추가
2. 값을 `true`로 설정

**Info.plist 코드 예시:**

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoadsInWebContent</key>
    <true/>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

---

## 4. Android 설정

Android API 레벨 30에서 특정 카드사로 결제 시도 시 `net::ERR_CLEARTEXT_NOT_PERMITTED` 오류가 발생할 수 있습니다.

### 4.1 AndroidManifest.xml 설정

`android/app/src/main/AndroidManifest.xml` 파일의 `<application>` 태그에 다음 속성 추가:

```xml
<manifest ...>
    ...
    <application
        ...
        android:usesCleartextTraffic="true">
    </application>
</manifest>
```

---

## 5. 코드 구현

### 5.1 포트원 서비스 생성

`lib/services/portone_service.dart` 파일이 이미 생성되어 있습니다.

**가맹점 코드 설정:**

```dart
class PortOneService {
  // TODO: 포트원 대시보드에서 발급받은 실제 가맹점 코드로 변경
  static const String userCode = 'imp00000000';
  
  // ... 나머지 코드
}
```

### 5.2 본인인증 화면 구현

`lib/screens/phone_auth_screen.dart` 파일이 이미 구현되어 있습니다.

**주요 기능:**
- 포트원 `IamportCertification` 위젯 사용
- 본인인증 완료 후 콜백 처리
- Firebase에 사용자 정보 저장

### 5.3 Firebase 저장 로직

`lib/services/auth_service.dart`의 `registerUserWithPortOne()` 메서드가 본인인증 결과를 Firebase에 저장합니다.

**저장되는 정보:**
- 휴대폰 번호
- 이름
- 생년월일
- 포트원 거래 고유번호 (impUid)
- 포트원 고유키 (uniqueKey)
- 사업자 정보
- 브랜드 정보

---

## 6. 테스트

### 6.1 테스트 가맹점 코드 사용

개발 중에는 포트원 테스트 가맹점 코드 `imp00000000`을 사용할 수 있습니다.

### 6.2 테스트 전화번호

포트원 대시보드에서 테스트 전화번호를 등록하여 테스트할 수 있습니다.

**다날 테스트:**
- 테스트 전화번호: 포트원 대시보드에서 확인
- 인증번호: `123456` (고정값)

**이니시스 통합인증 테스트:**
- 테스트 전화번호: 포트원 대시보드에서 확인
- 인증번호: `123456` (고정값)

### 6.3 앱 실행 및 테스트

```bash
# iOS 시뮬레이터에서 실행
flutter run -d ios

# Android 에뮬레이터에서 실행
flutter run -d android

# 실제 디바이스에서 실행
flutter run
```

### 6.4 테스트 시나리오

1. **사업자 인증 화면** (`/business-auth`)
   - 사업자등록번호 입력
   - 사업자 정보 확인

2. **본인인증 화면** (`/phone-auth`)
   - 포트원 본인인증 화면 표시
   - 휴대폰 번호 입력
   - 본인인증 완료

3. **결과 확인**
   - Firebase Firestore에 사용자 정보 저장 확인
   - 브랜드 리뷰 화면으로 이동 확인

---

## 7. 문제 해결

### 7.1 패키지 설치 오류

**문제:** `flutter pub get` 실행 시 오류 발생

**해결:**
```bash
flutter clean
flutter pub get
```

### 7.2 iOS 빌드 오류

**문제:** Info.plist 설정 오류

**해결:**
1. Xcode에서 `ios/Runner.xcworkspace` 열기
2. Info.plist 파일 확인
3. 위의 iOS 설정 항목들이 모두 추가되었는지 확인

### 7.3 Android 빌드 오류

**문제:** `usesCleartextTraffic` 관련 오류

**해결:**
- `AndroidManifest.xml`에 `android:usesCleartextTraffic="true"` 추가 확인

### 7.4 본인인증 화면이 열리지 않음

**문제:** 포트원 본인인증 화면이 표시되지 않음

**해결:**
1. 가맹점 코드가 올바른지 확인
2. 네트워크 연결 확인
3. 포트원 대시보드에서 서비스 활성화 상태 확인

### 7.5 콜백이 호출되지 않음

**문제:** 본인인증 완료 후 콜백 함수가 실행되지 않음

**해결:**
1. App Scheme이 올바르게 설정되었는지 확인
2. `phone_auth_screen.dart`의 콜백 함수 확인
3. 포트원 대시보드에서 콜백 URL 설정 확인

### 7.6 Firebase 저장 오류

**문제:** 본인인증은 성공했지만 Firebase에 저장되지 않음

**해결:**
1. Firebase 초기화 확인 (`main.dart`)
2. Firestore 보안 규칙 확인
3. `auth_service.dart`의 `registerUserWithPortOne()` 메서드 확인

---

## 8. 운영 환경 배포 전 체크리스트

- [ ] 포트원 대시보드에서 실제 가맹점 코드 발급
- [ ] `portone_service.dart`의 `userCode`를 실제 가맹점 코드로 변경
- [ ] iOS App Scheme을 실제 앱 번들 ID로 설정
- [ ] Android 패키지명 확인
- [ ] 포트원 대시보드에서 운영 환경 설정 확인
- [ ] 본인인증 테스트 완료
- [ ] Firebase 보안 규칙 프로덕션 모드로 변경

---

## 9. 참고 자료

- [포트원 공식 문서](https://developers.portone.io/)
- [포트원 Flutter SDK 문서](https://pub.dev/packages/portone_flutter)
- [포트원 대시보드](https://admin.portone.io/)
- [포트원 본인인증 API 문서](https://portone.gitbook.io/docs/api/api-5/api-2)

---

## 10. 코드 구조

```
lib/
├── services/
│   ├── portone_service.dart      # 포트원 본인인증 서비스
│   └── auth_service.dart          # Firebase 저장 로직 (registerUserWithPortOne)
├── screens/
│   └── phone_auth_screen.dart     # 본인인증 화면
└── models/
    └── user_model.dart            # 사용자 모델
```

---

## 11. 주요 코드 예시

### 11.1 본인인증 데이터 생성

```dart
final certificationData = PortOneService.createCertificationData(
  pg: 'danal', // 다날 휴대폰 본인인증
  // phone: '01012345678', // 선택사항
  // name: '홍길동', // 선택사항
);
```

### 11.2 본인인증 화면 표시

```dart
IamportCertification(
  userCode: PortOneService.userCode,
  data: certificationData,
  callback: (Map<String, String> result) {
    // 본인인증 완료 후 처리
  },
)
```

### 11.3 본인인증 결과 파싱

```dart
final certificationData = PortOneService.parseCertificationResult(result);
if (certificationData != null) {
  // 성공 처리
  final phoneNumber = certificationData['phone'];
  final name = certificationData['name'];
  // ...
}
```

### 11.4 Firebase에 저장

```dart
await _authService.registerUserWithPortOne(
  certificationResult: certificationData,
  businessInfo: businessInfo,
);
```

---

## 12. FAQ

### Q: 테스트 가맹점 코드로 운영할 수 있나요?

A: 아니요. 테스트 가맹점 코드(`imp00000000`)는 개발/테스트 용도로만 사용 가능합니다. 운영 환경에서는 포트원 대시보드에서 발급받은 실제 가맹점 코드를 사용해야 합니다.

### Q: 다날과 이니시스 통합인증 중 어떤 것을 사용해야 하나요?

A: 다날은 휴대폰 본인인증만 지원하고, 이니시스 통합인증은 휴대폰 본인인증과 공동인증서를 모두 지원합니다. 프로젝트 요구사항에 맞게 선택하세요.

### Q: 웹에서도 사용할 수 있나요?

A: 포트원 Flutter SDK는 모바일(iOS/Android) 전용입니다. 웹에서는 포트원 JavaScript SDK를 사용해야 합니다.

### Q: 본인인증 정보는 어디에 저장되나요?

A: 본인인증 결과는 Firebase Firestore의 `users` 컬렉션에 저장됩니다. 포트원 고유키(`uniqueKey`)를 사용하여 중복 가입을 방지할 수 있습니다.

---

**작성일:** 2026-01-28  
**버전:** 1.0.0
