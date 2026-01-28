import 'dart:convert';
import 'package:http/http.dart' as http;

class BusinessApiService {
  // 사업자등록번호 유효성 검증
  // 실제로는 국세청 API나 사업자 조회 API를 사용해야 합니다
  // 여기서는 예시 구조만 제공합니다
  
  static Future<BusinessInfo?> verifyBusinessRegistration(
    String registrationNumber,
  ) async {
    try {
      // TODO: 실제 API 엔드포인트로 교체 필요
      // 예: 국세청 사업자등록번호 조회 API 또는 다른 사업자 조회 서비스
      final response = await http.get(
        Uri.parse(
          'https://api.example.com/business/verify?number=$registrationNumber',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return BusinessInfo(
          registrationNumber: registrationNumber,
          businessName: data['businessName'] ?? '',
          businessType: data['businessType'] ?? '',
          status: data['status'] ?? '',
        );
      }
      return null;
    } catch (e) {
      // 개발 중에는 모의 데이터 반환
      return BusinessInfo(
        registrationNumber: registrationNumber,
        businessName: '테스트 사업자',
        businessType: '소매업',
        status: '정상',
      );
    }
  }
}

class BusinessInfo {
  final String registrationNumber;
  final String businessName;
  final String businessType;
  final String status;

  BusinessInfo({
    required this.registrationNumber,
    required this.businessName,
    required this.businessType,
    required this.status,
  });
}
