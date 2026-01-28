import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/business_api_service.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _codeSent = false;
  String? _verificationId;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final verificationId = await _authService.sendPhoneVerificationCode(
        _phoneController.text,
      );
      setState(() {
        _verificationId = verificationId;
        _codeSent = true;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = '오류가 발생했습니다';
      if (e is FirebaseAuthException) {
        errorMessage = _getAuthErrorMessage(e.code);
      } else {
        errorMessage = '오류가 발생했습니다: ${e.toString()}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  Future<void> _verifyCode() async {
    if (_verificationId == null || _codeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('인증 코드를 입력해주세요')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.verifyPhoneCode(
        verificationId: _verificationId!,
        smsCode: _codeController.text,
      );

      // 사용자 등록
      await _authService.registerUser(
        phoneNumber: _phoneController.text,
        businessRegistrationNumber: widget.businessInfo.registrationNumber,
        businessName: widget.businessInfo.businessName,
        businessType: widget.businessInfo.businessType,
      );

      if (!mounted) return;

      // 브랜드 리뷰 작성 화면으로 이동
      context.go('/review');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = '인증에 실패했습니다';
      if (e is FirebaseAuthException) {
        errorMessage = _getAuthErrorMessage(e.code);
      } else {
        errorMessage = '인증에 실패했습니다: ${e.toString()}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return '유효하지 않은 전화번호입니다';
      case 'too-many-requests':
        return '요청이 너무 많습니다. 잠시 후 다시 시도해주세요';
      case 'session-expired':
        return '인증 세션이 만료되었습니다. 다시 시도해주세요';
      case 'invalid-verification-code':
        return '인증 코드가 올바르지 않습니다';
      case 'invalid-verification-id':
        return '인증 ID가 올바르지 않습니다';
      default:
        return '인증 오류가 발생했습니다: $code';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('본인 인증'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '휴대폰 본인 인증',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '안전한 서비스 이용을 위해 필요합니다',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: '휴대폰 번호',
                  hintText: '010-1234-5678',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                enabled: !_codeSent,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '휴대폰 번호를 입력해주세요';
                  }
                  return null;
                },
              ),
              if (_codeSent) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: '인증 코드',
                    hintText: '6자리 코드',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : (_codeSent ? _verifyCode : _sendCode),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(_codeSent ? '인증 완료' : '인증 코드 전송'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
