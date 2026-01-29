import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/brand_model.dart';
import '../constants/app_constants.dart';

class BrandService {
  FirebaseFirestore? _firestore;

  BrandService() {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
      }
    } catch (e) {
      _firestore = null;
    }
  }

  bool get isInitialized => _firestore != null;

  // 브랜드 매칭 (사업자명 기반)
  Future<String?> matchBrand(String businessName) async {
    for (final entry in AppConstants.brandKeywords.entries) {
      final brandName = entry.key;
      final keywords = entry.value;
      
      for (final keyword in keywords) {
        if (businessName.contains(keyword)) {
          // 브랜드가 존재하는지 확인하고 없으면 생성
          await ensureBrandExists(brandName);
          return brandName;
        }
      }
    }
    return null;
  }

  // 브랜드 존재 확인 및 생성
  Future<void> ensureBrandExists(String brandName) async {
    if (_firestore == null) return;
    
    final brandRef = _firestore!.collection('brands').doc(brandName);
    final doc = await brandRef.get();
    
    if (!doc.exists) {
      await brandRef.set({
        'id': brandName,
        'name': brandName,
        'memberCount': 0,
        'isActive': false,
        'averageRatings': {},
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // 브랜드 정보 가져오기
  Future<BrandModel?> getBrand(String brandId) async {
    if (_firestore == null) return null;
    
    final doc = await _firestore!.collection('brands').doc(brandId).get();
    if (doc.exists) {
      return BrandModel.fromMap({'id': brandId, ...doc.data()!});
    }
    return null;
  }

  // 브랜드 멤버 수 업데이트
  Future<void> updateMemberCount(String brandId, int delta) async {
    if (_firestore == null) return;
    
    final brandRef = _firestore!.collection('brands').doc(brandId);
    await brandRef.update({
      'memberCount': FieldValue.increment(delta),
    });

    // 멤버 수 확인하여 게시판 활성화 여부 결정
    final brand = await getBrand(brandId);
    if (brand != null) {
      final shouldBeActive = brand.memberCount >= AppConstants.minMembersForBoardActivation;
      if (brand.isActive != shouldBeActive) {
        await brandRef.update({'isActive': shouldBeActive});
      }
    }
  }

  // 브랜드 평균 별점 업데이트
  Future<void> updateAverageRatings(String brandId) async {
    if (_firestore == null) return;
    
    final reviewsSnapshot = await _firestore!
        .collection('brandReviews')
        .where('brandId', isEqualTo: brandId)
        .get();

    if (reviewsSnapshot.docs.isEmpty) return;

    final Map<String, List<int>> categoryRatings = {};
    
    for (final doc in reviewsSnapshot.docs) {
      final ratings = doc.data()['ratings'] as Map<String, dynamic>;
      ratings.forEach((category, rating) {
        categoryRatings.putIfAbsent(category, () => []).add(rating as int);
      });
    }

    final Map<String, double> averages = {};
    categoryRatings.forEach((category, ratings) {
      final sum = ratings.fold(0, (a, b) => a + b);
      averages[category] = sum / ratings.length;
    });

    await _firestore!.collection('brands').doc(brandId).update({
      'averageRatings': averages,
    });
  }
}
