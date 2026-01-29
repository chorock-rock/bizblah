import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portone_flutter/iamport_certification.dart';
import 'package:portone_flutter/model/certification_data.dart';
import '../services/auth_service.dart';
import '../services/business_api_service.dart';
import '../services/portone_service.dart';

class PhoneAuthScreen extends StatefulWidget {
  final BusinessInfo businessInfo;
  
  const PhoneAuthScreen({
    super.key,
    required this.businessInfo,
  });

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  /// 포트원 본인인증 콜백 처리
  Future<void> _handleCertificationCallback(Map<String, String> result) async {
    setState(() => _isLoading = true);

    try {
      // 본인인증 결과 파싱
      final certificationData = PortOneService.parseCertificationResult(result);
      
      if (certificationData == null) {
        // 본인인증 실패
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('본인인증에 실패했습니다.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Firebase에 사용자 정보 저장
      await _authService.registerUserWithPortOne(
        certificationResult: certificationData,
        businessInfo: widget.businessInfo,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      // 브랜드 리뷰 작성 화면으로 이동
      context.go('/review');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('오류가 발생했습니다: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 포트원 본인인증 데이터 생성
    final certificationData = PortOneService.createCertificationData(
      pg: 'danal', // 다날 휴대폰 본인인증 사용
      // phone: null, // 사용자가 직접 입력하도록 함
      // name: null, // 사용자가 직접 입력하도록 함
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('본인 인증'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : IamportCertification(
              appBar: AppBar(
                title: const Text('본인 인증'),
              ),
              // 웹뷰 로딩 컴포넌트
              initialChild: Container(
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        '본인인증 페이지를 불러오는 중...',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              // [필수입력] 가맹점 식별 코드
              userCode: PortOneService.userCode,
              // [필수입력] 본인인증 데이터
              data: certificationData,
              // [필수입력] 콜백 함수
              callback: _handleCertificationCallback,
            ),
    );
  }
}
