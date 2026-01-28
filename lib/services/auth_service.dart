import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'brand_service.dart';
import 'business_api_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final BrandService _brandService = BrandService();

  // 현재 사용자
  User? get currentUser => _auth.currentUser;

  // 현재 사용자 스트림
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 사업자 인증
  Future<BusinessInfo?> verifyBusiness(String registrationNumber) async {
    return await BusinessApiService.verifyBusinessRegistration(registrationNumber);
  }

  // 휴대폰 인증 코드 전송
  Future<String> sendPhoneVerificationCode(String phoneNumber) async {
    final completer = Completer<String>();
    
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // 자동 인증 완료 (Android)
        await _auth.signInWithCredential(credential);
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
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  // 사용자 등록 (사업자 정보 + 브랜드 매칭)
  Future<UserModel> registerUser({
    required String phoneNumber,
    required String businessRegistrationNumber,
    required String businessName,
    required String businessType,
  }) async {
    final user = _auth.currentUser;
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

    await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

    // 브랜드 멤버 수 증가
    await _brandService.updateMemberCount(brandName, 1);

    return userModel;
  }

  // 사용자 정보 가져오기
  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  // 로그아웃
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
