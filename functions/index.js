// Firebase Cloud Functions 예시
// 실제 사용 시 functions 폴더에서 npm install 후 배포

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// 브랜드 멤버 수 업데이트 트리거
exports.onUserCreate = functions.firestore
  .document('users/{userId}')
  .onCreate(async (snap, context) => {
    const userData = snap.data();
    const brandId = userData.brandId;

    if (!brandId) return null;

    const brandRef = admin.firestore().collection('brands').doc(brandId);
    await brandRef.update({
      memberCount: admin.firestore.FieldValue.increment(1),
    });

    // 멤버 수 확인하여 게시판 활성화
    const brandDoc = await brandRef.get();
    const brandData = brandDoc.data();
    const minMembers = 7;

    if (brandData.memberCount >= minMembers && !brandData.isActive) {
      await brandRef.update({ isActive: true });
    }

    return null;
  });

// 브랜드 리뷰 작성 시 평균 별점 업데이트
exports.onReviewCreate = functions.firestore
  .document('brandReviews/{reviewId}')
  .onCreate(async (snap, context) => {
    const reviewData = snap.data();
    const brandId = reviewData.brandId;

    if (!brandId) return null;

    // 해당 브랜드의 모든 리뷰 가져오기
    const reviewsSnapshot = await admin.firestore()
      .collection('brandReviews')
      .where('brandId', '==', brandId)
      .get();

    if (reviewsSnapshot.empty) return null;

    // 카테고리별 평균 계산
    const categoryRatings = {};
    
    reviewsSnapshot.docs.forEach(doc => {
      const ratings = doc.data().ratings;
      Object.keys(ratings).forEach(category => {
        if (!categoryRatings[category]) {
          categoryRatings[category] = [];
        }
        categoryRatings[category].push(ratings[category]);
      });
    });

    const averages = {};
    Object.keys(categoryRatings).forEach(category => {
      const ratings = categoryRatings[category];
      const sum = ratings.reduce((a, b) => a + b, 0);
      averages[category] = sum / ratings.length;
    });

    // 브랜드 문서 업데이트
    await admin.firestore()
      .collection('brands')
      .doc(brandId)
      .update({ averageRatings: averages });

    return null;
  });

// 사업자 조회 API (예시)
exports.verifyBusiness = functions.https.onCall(async (data, context) => {
  const registrationNumber = data.registrationNumber;

  if (!registrationNumber) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      '사업자등록번호가 필요합니다'
    );
  }

  // TODO: 실제 사업자 조회 API 호출
  // 예: 국세청 API 또는 다른 사업자 조회 서비스
  
  // 모의 응답 (실제로는 API 호출)
  return {
    registrationNumber: registrationNumber,
    businessName: '테스트 사업자',
    businessType: '소매업',
    status: '정상',
  };
});
