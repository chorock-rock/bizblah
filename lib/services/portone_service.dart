import 'package:uuid/uuid.dart';
import 'package:portone_flutter/model/certification_data.dart';

/// 포트원 본인인증 서비스
class PortOneService {
  // 포트원 가맹점 코드 (실제 사용 시 환경변수나 설정 파일에서 관리)
  // 테스트: imp00000000
  // 실제: 포트원 대시보드에서 발급받은 가맹점 코드 사용
  static const String userCode = 'imp00000000'; // TODO: 실제 가맹점 코드로 변경
  
  /// 본인인증 데이터 생성
  /// 
  /// [phoneNumber] 휴대폰 번호 (선택사항)
  /// [name] 이름 (선택사항)
  /// [carrier] 통신사 (SKT, KTF, LGT, MVNO) (선택사항)
  /// [pg] PG사 ('danal' 또는 'inicis_unified') (기본값: 'danal')
  /// 
  /// 반환값: CertificationData 객체
  static CertificationData createCertificationData({
    String? phoneNumber,
    String? name,
    String? carrier,
    String pg = 'danal',
    String? mRedirectUrl, // 이니시스 통합인증 시 필수
  }) {
    final uuid = const Uuid();
    final merchantUid = 'cert_${DateTime.now().millisecondsSinceEpoch}';
    
    return CertificationData(
      pg: pg,
      merchantUid: merchantUid,
      company: 'BIZBLAH', // 회사명 또는 URL
      phone: phoneNumber,
      name: name,
      carrier: carrier,
      mRedirectUrl: mRedirectUrl, // 이니시스 통합인증 시 필수
    );
  }
  
  /// 본인인증 결과 파싱
  /// 
  /// [result] 포트원 콜백에서 받은 결과 Map
  /// 
  /// 반환값: 파싱된 본인인증 결과
  static Map<String, dynamic>? parseCertificationResult(
    Map<String, String> result,
  ) {
    // 성공 여부 확인
    final success = result['success'] == 'true';
    if (!success) {
      return null;
    }
    
    // 본인인증 성공 시 반환되는 정보
    return {
      'success': true,
      'impUid': result['imp_uid'], // 포트원 거래 고유번호
      'merchantUid': result['merchant_uid'], // 주문번호
      'phone': result['phone'], // 휴대폰 번호
      'name': result['name'], // 이름
      'birthday': result['birthday'], // 생년월일 (YYYYMMDD)
      'gender': result['gender'], // 성별 (M/F)
      'carrier': result['carrier'], // 통신사
      'certified': result['certified'], // 인증 여부
      'certifiedAt': result['certified_at'], // 인증 일시
      'uniqueKey': result['unique_key'], // 고유키
      'uniqueInSite': result['unique_in_site'], // 사이트 내 고유값
      'foreigner': result['foreigner'], // 외국인 여부
      'origin': result['origin'], // 본인인증 경로
    };
  }
}
