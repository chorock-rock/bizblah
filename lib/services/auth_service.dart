import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'brand_service.dart';
import 'business_api_service.dart';
import 'portone_service.dart';

class AuthService {
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  final BrandService _brandService = BrandService();

  AuthService() {
    try {
      // Firebase가 초기화되어 있는지 확인
      if (Firebase.apps.isNotEmpty) {
        _auth = FirebaseAuth.instance;
        _firestore = FirebaseFirestore.instance;
      }
    } catch (e) {
      // Firebase가 초기화되지 않은 경우
      _auth = null;
      _firestore = null;
    }
  }

  bool get isInitialized => _auth != null && _firestore != null;

  // 현재 사용자
  User? get currentUser => _auth?.currentUser;

  // 현재 사용자 스트림
  Stream<User?> get authStateChanges {
    if (_auth == null) {
      return Stream.value(null);
    }
    return _auth!.authStateChanges();
  }

  // 사업자 인증
  Future<BusinessInfo?> verifyBusiness(String registrationNumber) async {
    return await BusinessApiService.verifyBusinessRegistration(registrationNumber);
  }

  // 휴대폰 인증 코드 전송
  Future<String> sendPhoneVerificationCode(String phoneNumber) async {
    if (_auth == null) {
      throw Exception('Firebase가 초기화되지 않았습니다.');
    }
    
    final completer = Completer<String>();
    
    await _auth!.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // 자동 인증 완료 (Android)
        if (_auth != null) {
          await _auth!.signInWithCredential(credential);
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        // 타임아웃
      },
    );
    
    return completer.future;
  }

  // 휴대폰 인증 코드 확인
  Future<UserCredential> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    if (_auth == null) {
      throw Exception('Firebase가 초기화되지 않았습니다.');
    }
    
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth!.signInWithCredential(credential);
  }

  // 사용자 등록 (사업자 정보 + 브랜드 매칭)
  Future<UserModel> registerUser({
    required String phoneNumber,
    required String businessRegistrationNumber,
    required String businessName,
    required String businessType,
  }) async {
    if (_auth == null || _firestore == null) {
      throw Exception('Firebase가 초기화되지 않았습니다.');
    }
    
    final user = _auth!.currentUser;
    if (user == null) {
      throw Exception('사용자가 인증되지 않았습니다.');
    }

    // 브랜드 매칭
    final brandName = await _brandService.matchBrand(businessName);
    if (brandName == null) {
      throw Exception('브랜드를 매칭할 수 없습니다.');
    }

    // 브랜드 존재 확인 및 생성
    await _brandService.ensureBrandExists(brandName);

    // 사용자 정보 저장
    final userModel = UserModel(
      uid: user.uid,
      phoneNumber: phoneNumber,
      businessRegistrationNumber: businessRegistrationNumber,
      businessName: businessName,
      businessType: businessType,
      brandId: brandName,
      brandName: brandName,
      createdAt: DateTime.now(),
    );

    await _firestore!.collection('users').doc(user.uid).set(userModel.toMap());

    // 브랜드 멤버 수 증가
    await _brandService.updateMemberCount(brandName, 1);

    return userModel;
  }

  // 사용자 정보 가져오기
  Future<UserModel?> getUser(String uid) async {
    if (_firestore == null) {
      return null;
    }
    
    final doc = await _firestore!.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  // 포트원 본인인증 후 사용자 등록
  /// 
  /// [certificationResult] 포트원 본인인증 결과
  /// [businessInfo] 사업자 정보
  /// 
  /// 반환값: 등록된 사용자 정보
  Future<UserModel> registerUserWithPortOne({
    required Map<String, dynamic> certificationResult,
    required BusinessInfo businessInfo,
  }) async {
    if (_firestore == null) {
      throw Exception('Firebase가 초기화되지 않았습니다.');
    }
    
    // 본인인증 정보 추출
    final phoneNumber = certificationResult['phone'] as String?;
    final name = certificationResult['name'] as String?;
    final birthday = certificationResult['birthday'] as String?;
    final impUid = certificationResult['impUid'] as String?;
    final uniqueKey = certificationResult['uniqueKey'] as String?;
    
    if (phoneNumber == null) {
      throw Exception('본인인증 정보가 올바르지 않습니다.');
    }
    
    // 고유 사용자 ID 생성 (포트원 uniqueKey 사용 또는 UUID 생성)
    final userId = uniqueKey ?? const Uuid().v4();
    
    // 브랜드 매칭
    final brandName = await _brandService.matchBrand(businessInfo.businessName);
    if (brandName == null) {
      throw Exception('브랜드를 매칭할 수 없습니다.');
    }
    
    // 브랜드 존재 확인 및 생성
    await _brandService.ensureBrandExists(brandName);
    
    // 사용자 정보 저장
    final userModel = UserModel(
      uid: userId,
      phoneNumber: phoneNumber,
      businessRegistrationNumber: businessInfo.registrationNumber,
      businessName: businessInfo.businessName,
      businessType: businessInfo.businessType,
      brandId: brandName,
      brandName: brandName,
      createdAt: DateTime.now(),
    );
    
    // Firestore에 사용자 정보 저장 (본인인증 정보 포함)
    final userData = userModel.toMap();
    userData['portoneImpUid'] = impUid; // 포트원 거래 고유번호
    userData['portoneUniqueKey'] = uniqueKey; // 포트원 고유키
    userData['name'] = name; // 본인인증 이름
    userData['birthday'] = birthday; // 생년월일
    userData['certifiedAt'] = certificationResult['certifiedAt']; // 인증 일시
    
    await _firestore!.collection('users').doc(userId).set(userData);
    
    // 브랜드 멤버 수 증가
    await _brandService.updateMemberCount(brandName, 1);
    
    return userModel;
  }
  
  // 포트원 본인인증으로 로그인한 사용자 정보 가져오기
  Future<UserModel?> getUserByPhoneNumber(String phoneNumber) async {
    if (_firestore == null) {
      return null;
    }
    
    final query = await _firestore!
        .collection('users')
        .where('phoneNumber', isEqualTo: phoneNumber)
        .limit(1)
        .get();
    
    if (query.docs.isNotEmpty) {
      return UserModel.fromMap(query.docs.first.data());
    }
    return null;
  }
  
  // 로그아웃
  Future<void> signOut() async {
    if (_auth != null) {
      await _auth!.signOut();
    }
  }
}
